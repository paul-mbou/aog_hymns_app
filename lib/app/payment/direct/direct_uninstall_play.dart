import 'dart:async';
import 'dart:developer' as developer;

import 'package:aog_hymns_app/app/splash/splash_completion.dart';
import 'package:aog_hymns_app/core/navigation/root_navigator.dart';
import 'package:aog_hymns_app/core/utils/app_links.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('fgm.direct/installer');

/// On Direct launch, offer to remove the Play package if it is still installed.
class DirectUninstallPlayPrompt extends StatefulWidget {
  const DirectUninstallPlayPrompt({super.key, required this.child});

  final Widget child;

  @override
  State<DirectUninstallPlayPrompt> createState() =>
      _DirectUninstallPlayPromptState();
}

class _DirectUninstallPlayPromptState extends State<DirectUninstallPlayPrompt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_maybePrompt());
    });
  }

  Future<void> _maybePrompt() async {
    try {
      final installedFuture = _channel.invokeMethod<bool>(
        'isPackageInstalled',
        {'packageName': AppLinks.playPackageName},
      );
      // Splash uses pushReplacement; showing earlier would dismiss this dialog.
      await waitForSplashCompleted();
      if (!mounted) return;

      final installed = await installedFuture;
      if (installed != true || !mounted) return;

      final navContext = rootNavigatorKey.currentContext;
      if (navContext == null || !navContext.mounted) return;

      final l10n = AppLocalizations.of(navContext)!;
      final go = await showDialog<bool>(
        context: navContext,
        useRootNavigator: true,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.directUninstallPlayTitle),
          content: Text(l10n.directUninstallPlayBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.directUninstallPlayCta),
            ),
          ],
        ),
      );
      if (go == true) {
        await _channel.invokeMethod<void>('uninstallPackage', {
          'packageName': AppLinks.playPackageName,
        });
      }
    } catch (e, st) {
      developer.log(
        'Play uninstall prompt skipped',
        name: 'direct.uninstall_play',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
