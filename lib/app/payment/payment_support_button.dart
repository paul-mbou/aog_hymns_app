import 'package:aog_hymns_app/app/settings/support_actions.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Emails support from a payment surface. Stays tappable while a charge runs.
class PaymentSupportButton extends StatelessWidget {
  const PaymentSupportButton({super.key});

  Future<void> _contact(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    var version = '';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version} (${info.buildNumber})';
    } catch (_) {}
    if (!context.mounted) return;
    final launched = await SupportActions.sendMail(
      subject: l10n.payWallContactSupportSubject,
      body: l10n.payWallContactSupportBody(version),
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l10n.reportHymnEmailFailed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextButton.icon(
      onPressed: () => _contact(context),
      icon: const Icon(LucideIcons.mail, size: 16),
      label: Text(
        l10n.payWallContactSupport,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
