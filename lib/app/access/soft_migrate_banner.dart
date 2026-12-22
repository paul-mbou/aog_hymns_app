import 'dart:io';

import 'package:aog_hymns_app/app/access/local_entitlements.dart';
import 'package:aog_hymns_app/core/distribution/cemac_countries.dart';
import 'package:aog_hymns_app/core/distribution/distribution.dart';
import 'package:aog_hymns_app/core/utils/app_links.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Play-only: steers unpaid Cameroon users to the MoMo APK download page.
class SoftMigrateBanner extends ConsumerWidget {
  const SoftMigrateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isDirectDistributionProvider)) {
      return const SizedBox.shrink();
    }
    return FutureBuilder<bool>(
      future: _shouldShow(ref),
      builder: (context, snap) {
        if (snap.data != true) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final scheme = Theme.of(context).colorScheme;
        return Material(
          color: scheme.tertiaryContainer,
          child: SafeArea(
            top: false,
            child: InkWell(
              onTap: () => launchUrl(
                Uri.parse(AppLinks.directDownloadPage),
                mode: LaunchMode.externalApplication,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.softMigrateBody,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                    Text(
                      l10n.softMigrateCta,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _shouldShow(WidgetRef ref) async {
    final purchased = await ref.read(localEntitlementsProvider).isPurchased();
    if (purchased) return false;
    final country = countryFromLocaleName(Platform.localeName);
    return isMomoDistributionCountry(country);
  }
}
