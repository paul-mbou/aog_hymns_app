package com.apps_industry.aog_hymns_app

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class DirectMainActivity : FlutterActivity() {
    private val channelName = "fgm.direct/installer"
    private val worker = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startUpdateDownload" -> {
                        val url = call.argument<String>("url")
                        val sha = call.argument<String>("sha256")
                        val code = call.argument<Int>("versionCode")
                        if (url == null || sha == null || code == null) {
                            result.error("bad_args", "url, sha256, versionCode required", null)
                            return@setMethodCallHandler
                        }
                        val title = call.argument<String>("title") ?: ""
                        val description = call.argument<String>("description") ?: ""
                        runInBackground(result, "download_unavailable") {
                            DirectApkUpdater.start(applicationContext, url, sha, code, title, description)
                        }
                    }

                    "updateStatus" ->
                        runInBackground(result, "status_failed") {
                            DirectApkUpdater.status(applicationContext)
                        }

                    "installUpdate" ->
                        runInBackground(result, "install_failed") {
                            DirectApkUpdater.install(applicationContext)
                        }

                    "clearUpdate" ->
                        runInBackground(result, "clear_failed") {
                            DirectApkUpdater.clear(applicationContext)
                            null
                        }

                    "openInstallPermissionSettings" -> {
                        openInstallPermissionSettings()
                        result.success(null)
                    }

                    "isPackageInstalled" -> {
                        val pkg = call.argument<String>("packageName")
                        if (pkg == null) {
                            result.error("bad_args", "packageName required", null)
                            return@setMethodCallHandler
                        }
                        result.success(isInstalled(pkg))
                    }

                    "uninstallPackage" -> {
                        val pkg = call.argument<String>("packageName")
                        if (pkg == null) {
                            result.error("bad_args", "packageName required", null)
                            return@setMethodCallHandler
                        }
                        try {
                            uninstallPackage(pkg)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("uninstall_failed", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun isInstalled(packageName: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    /** Opens the system uninstall UI for [packageName] (user still confirms). */
    private fun uninstallPackage(packageName: String) {
        val packageUri = Uri.parse("package:$packageName")
        try {
            startActivity(
                Intent(Intent.ACTION_DELETE, packageUri).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                },
            )
        } catch (_: android.content.ActivityNotFoundException) {
            // Fallback: app info screen (Uninstall is available there).
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    packageUri,
                ).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                },
            )
        }
    }

    private fun openInstallPermissionSettings() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        try {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"),
                ),
            )
        } catch (_: android.content.ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SECURITY_SETTINGS))
        }
    }

    private fun runInBackground(
        result: MethodChannel.Result,
        errorCode: String,
        work: () -> Any?,
    ) {
        worker.execute {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error(errorCode, e.message, null) }
            }
        }
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }
}
