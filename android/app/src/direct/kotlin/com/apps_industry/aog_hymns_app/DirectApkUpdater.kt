package com.apps_industry.aog_hymns_app

import android.app.DownloadManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import java.io.File
import java.io.FileInputStream
import java.security.DigestInputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * Sideload updates for the Direct flavor.
 *
 * The APK is fetched by the system [DownloadManager] so it keeps going while the
 * app is in background or killed, survives network drops, and never sits in the
 * Dart heap. Installation goes through [PackageInstaller] off the UI thread with
 * single-pass SHA-256 verification and a non-exported status receiver.
 */
object DirectApkUpdater {
    const val ACTION_INSTALL_STATUS = "com.apps_industry.aog_hymns.direct.INSTALL_STATUS"
    const val ACTION_OPEN_UPDATE = "com.apps_industry.aog_hymns.direct.OPEN_UPDATE"

    private const val ALLOWED_HOST = "github.com"
    private const val ALLOWED_PATH_PREFIX = "/paul-mbou/ag-hymns-apk/releases/download/"
    private val SHA256_REGEX = Regex("^[0-9a-fA-F]{64}$")

    private const val PREFS = "ag_direct_update"
    private const val KEY_ID = "download_id"
    private const val KEY_VERSION = "version_code"
    private const val KEY_SHA = "sha256"
    private const val KEY_SESSION_ID = "install_session_id"
    private const val KEY_INSTALL_ERROR = "install_error"
    private const val APK_MIME = "application/vnd.android.package-archive"
    private const val NOTIFICATION_CHANNEL = "direct_updates"
    private const val NOTIFICATION_ID = 7301

    internal val receiverExecutor = Executors.newSingleThreadExecutor()

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun downloads(context: Context): DownloadManager =
        context.getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager

    internal fun isTrackedDownloadId(context: Context, downloadId: Long): Boolean =
        downloadId >= 0 && downloadId == prefs(context).getLong(KEY_ID, -1)

    private fun isValidReleaseUrl(rawUrl: String): Boolean {
        val uri = Uri.parse(rawUrl)
        if (!"https".equals(uri.scheme, ignoreCase = true)) return false
        if (!ALLOWED_HOST.equals(uri.host, ignoreCase = true)) return false
        if (uri.userInfo != null || uri.port != -1) return false
        if (uri.query != null || uri.fragment != null) return false
        val path = uri.path ?: return false
        if (!path.startsWith(ALLOWED_PATH_PREFIX)) return false
        if (uri.pathSegments.any { it == "." || it == ".." }) return false
        return true
    }

    /** Enqueues [url] unless the same version is already queued or downloaded. */
    fun start(
        context: Context,
        url: String,
        sha256: String,
        versionCode: Int,
        title: String,
        description: String,
    ): Map<String, Any?> {
        if (versionCode <= 0 || !SHA256_REGEX.matches(sha256) || !isValidReleaseUrl(url)) {
            throw IllegalArgumentException("Invalid release update parameters")
        }

        val prefs = prefs(context)
        val sameRelease =
            prefs.getLong(KEY_ID, -1) >= 0 &&
                prefs.getInt(KEY_VERSION, -1) == versionCode &&
                prefs.getString(KEY_SHA, null).equals(sha256, ignoreCase = true)
        if (sameRelease) {
            val current = status(context)
            if (current["state"] in setOf("pending", "running", "paused", "successful")) {
                return current
            }
        }
        clear(context)

        val fileName = "ag-hymns-direct-$versionCode.apk"
        context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
            ?.let { File(it, fileName) }
            ?.takeIf { it.exists() }
            ?.delete()

        val request =
            DownloadManager.Request(Uri.parse(url))
                .setTitle(title)
                .setDescription(description)
                .setMimeType(APK_MIME)
                .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE)
                .setAllowedOverMetered(true)
                .setAllowedOverRoaming(true)
                .setDestinationInExternalFilesDir(
                    context,
                    Environment.DIRECTORY_DOWNLOADS,
                    fileName,
                )
        val id = downloads(context).enqueue(request)
        prefs.edit()
            .putLong(KEY_ID, id)
            .putInt(KEY_VERSION, versionCode)
            .putString(KEY_SHA, sha256.lowercase())
            .remove(KEY_SESSION_ID)
            .remove(KEY_INSTALL_ERROR)
            .apply()
        return status(context)
    }

    fun status(context: Context): Map<String, Any?> {
        val prefs = prefs(context)
        val id = prefs.getLong(KEY_ID, -1)
        val result =
            mutableMapOf<String, Any?>(
                "state" to "none",
                "versionCode" to prefs.getInt(KEY_VERSION, -1),
                "downloaded" to 0L,
                "total" to -1L,
                "installError" to prefs.getString(KEY_INSTALL_ERROR, null),
            )
        if (id < 0) return result

        downloads(context).query(DownloadManager.Query().setFilterById(id))?.use { c ->
            if (!c.moveToFirst()) {
                prefs.edit().clear().apply()
                result["versionCode"] = -1
                return result
            }
            val status = c.getInt(c.getColumnIndexOrThrow(DownloadManager.COLUMN_STATUS))
            result["state"] =
                when (status) {
                    DownloadManager.STATUS_PENDING -> "pending"
                    DownloadManager.STATUS_RUNNING -> "running"
                    DownloadManager.STATUS_PAUSED -> "paused"
                    DownloadManager.STATUS_SUCCESSFUL -> "successful"
                    DownloadManager.STATUS_FAILED -> "failed"
                    else -> "none"
                }
            result["downloaded"] =
                c.getLong(c.getColumnIndexOrThrow(DownloadManager.COLUMN_BYTES_DOWNLOADED_SO_FAR))
            result["total"] =
                c.getLong(c.getColumnIndexOrThrow(DownloadManager.COLUMN_TOTAL_SIZE_BYTES))
        }
        return result
    }

    /** Removes the queued/downloaded APK and its bookkeeping. */
    fun clear(context: Context) {
        val prefs = prefs(context)
        val id = prefs.getLong(KEY_ID, -1)
        if (id >= 0) {
            runCatching { downloads(context).remove(id) }
        }
        prefs.edit().clear().apply()
        NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
    }

    fun canInstall(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            context.packageManager.canRequestPackageInstalls()

    /**
     * Verifies and hands the downloaded APK to [PackageInstaller] in a single pass
     * (no TOCTOU window between hashing and streaming into the session).
     * Blocking (hash + copy of ~70 MB): never call on the main thread.
     *
     * @return `started`, `missing`, `corrupt` or `needs_permission`.
     */
    fun install(context: Context): String {
        val prefs = prefs(context)
        val id = prefs.getLong(KEY_ID, -1)
        val expectedSha = prefs.getString(KEY_SHA, null)
        if (id < 0 || expectedSha == null) return "missing"
        if (status(context)["state"] != "successful") return "missing"

        val file = downloadedFile(context, id) ?: return "missing"
        if (!canInstall(context)) return "needs_permission"

        prefs.edit().remove(KEY_INSTALL_ERROR).apply()
        NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)

        val params =
            PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
                .apply {
                    setAppPackageName(context.packageName)
                    setSize(file.length())
                }
        val installer = context.packageManager.packageInstaller
        val sessionId = installer.createSession(params)
        try {
            installer.openSession(sessionId).use { session ->
                val digest = MessageDigest.getInstance("SHA-256")
                DigestInputStream(FileInputStream(file), digest).use { input ->
                    session.openWrite("base.apk", 0, file.length()).use { out ->
                        input.copyTo(out, bufferSize = 64 * 1024)
                        session.fsync(out)
                    }
                }
                val actualSha = digest.digest().joinToString("") { "%02x".format(it) }
                if (!actualSha.equals(expectedSha, ignoreCase = true)) {
                    runCatching { installer.abandonSession(sessionId) }
                    clear(context)
                    return "corrupt"
                }

                prefs.edit().putInt(KEY_SESSION_ID, sessionId).apply()

                val flags =
                    PendingIntent.FLAG_UPDATE_CURRENT or
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            PendingIntent.FLAG_MUTABLE
                        } else {
                            0
                        }
                val callback =
                    PendingIntent.getBroadcast(
                        context,
                        sessionId,
                        Intent(context, DirectInstallStatusReceiver::class.java)
                            .setAction(ACTION_INSTALL_STATUS)
                            .setPackage(context.packageName),
                        flags,
                    )
                session.commit(callback.intentSender)
            }
        } catch (e: Exception) {
            runCatching { installer.abandonSession(sessionId) }
            throw e
        }
        return "started"
    }

    /**
     * Handles the [PackageInstaller] callback routed to non-exported
     * [DirectInstallStatusReceiver]. Verifies the session ID and ensures the
     * confirmation intent resolves to a system package before starting it.
     */
    fun handleInstallStatus(context: Context, intent: Intent) {
        val expectedSessionId = prefs(context).getInt(KEY_SESSION_ID, -1)
        val incomingSessionId = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -2)
        if (expectedSessionId < 0 || incomingSessionId != expectedSessionId) {
            return
        }

        val status =
            intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        when (status) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                val confirm =
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
                    } else {
                        @Suppress("DEPRECATION")
                        intent.getParcelableExtra(Intent.EXTRA_INTENT)
                    }
                if (confirm == null) {
                    recordInstallError(context, "no_confirm_intent")
                    return
                }
                val safeConfirm = Intent(confirm).apply {
                    flags =
                        (flags and
                            (Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                                Intent.FLAG_GRANT_PREFIX_URI_PERMISSION).inv()) or
                            Intent.FLAG_ACTIVITY_NEW_TASK
                }
                val resolved =
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        context.packageManager.resolveActivity(
                            safeConfirm,
                            PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()),
                        )
                    } else {
                        @Suppress("DEPRECATION")
                        context.packageManager.resolveActivity(
                            safeConfirm,
                            PackageManager.MATCH_DEFAULT_ONLY,
                        )
                    }
                val isSystemPackage =
                    resolved?.activityInfo?.applicationInfo?.let {
                        (it.flags and ApplicationInfo.FLAG_SYSTEM) != 0
                    } == true
                if (!isSystemPackage) {
                    recordInstallError(context, "untrusted_confirm_intent")
                    return
                }
                try {
                    context.startActivity(safeConfirm)
                } catch (_: Exception) {
                    recordInstallError(context, "confirm_failed")
                }
            }

            PackageInstaller.STATUS_SUCCESS -> clear(context)
            PackageInstaller.STATUS_FAILURE_ABORTED -> recordInstallError(context, "aborted")
            PackageInstaller.STATUS_FAILURE_CONFLICT,
            PackageInstaller.STATUS_FAILURE_INCOMPATIBLE,
            -> recordInstallError(context, "conflict")
            PackageInstaller.STATUS_FAILURE_STORAGE -> recordInstallError(context, "storage")
            else -> recordInstallError(context, "failed")
        }
    }

    private fun recordInstallError(context: Context, code: String) {
        prefs(context).edit()
            .putString(KEY_INSTALL_ERROR, code)
            .remove(KEY_SESSION_ID)
            .apply()
    }

    /** Posts "update ready" when the download finishes while the app is closed. */
    fun onDownloadComplete(context: Context, downloadId: Long) {
        if (!isTrackedDownloadId(context, downloadId)) return
        if (status(context)["state"] != "successful") return

        val manager = NotificationManagerCompat.from(context)
        if (!manager.areNotificationsEnabled()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val system = context.getSystemService(NotificationManager::class.java)
            system.createNotificationChannel(
                NotificationChannel(
                    NOTIFICATION_CHANNEL,
                    context.getString(R.string.direct_update_channel_name),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
        }
        val open =
            PendingIntent.getActivity(
                context,
                NOTIFICATION_ID,
                Intent(context, DirectMainActivity::class.java)
                    .setAction(ACTION_OPEN_UPDATE)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        val notification =
            NotificationCompat.Builder(context, NOTIFICATION_CHANNEL)
                .setSmallIcon(R.drawable.ic_stat_notification)
                .setContentTitle(context.getString(R.string.direct_update_ready_title))
                .setContentText(context.getString(R.string.direct_update_ready_body))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build()
        try {
            manager.notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // POST_NOTIFICATIONS revoked: the in-app prompt still offers install.
        }
    }

    private fun downloadedFile(context: Context, id: Long): File? {
        downloads(context).query(DownloadManager.Query().setFilterById(id))?.use { c ->
            if (!c.moveToFirst()) return null
            val uri = c.getString(c.getColumnIndexOrThrow(DownloadManager.COLUMN_LOCAL_URI))
                ?: return null
            val path = Uri.parse(uri).path ?: return null
            return File(path).takeIf { it.isFile }
        }
        return null
    }
}

/** Non-exported receiver for [PackageInstaller] session commit callbacks. */
class DirectInstallStatusReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != DirectApkUpdater.ACTION_INSTALL_STATUS) return
        DirectApkUpdater.handleInstallStatus(context.applicationContext, intent)
    }
}

/** DownloadManager completion -> "update ready" notification when app is closed. */
class DirectDownloadCompleteReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != DownloadManager.ACTION_DOWNLOAD_COMPLETE) return
        val id = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1)
        val appContext = context.applicationContext
        if (!DirectApkUpdater.isTrackedDownloadId(appContext, id)) return
        val pending = goAsync()
        DirectApkUpdater.receiverExecutor.execute {
            try {
                DirectApkUpdater.onDownloadComplete(appContext, id)
            } finally {
                pending.finish()
            }
        }
    }
}
