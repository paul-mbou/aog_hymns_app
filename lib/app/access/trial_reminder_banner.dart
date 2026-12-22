import 'package:aog_hymns_app/app/access/trial_access_provider.dart';
import 'package:aog_hymns_app/app/payment/unlock_paywall_screen.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Persistent reminder during the temporary preview. Not an ad.
class TrialReminderBanner extends ConsumerWidget {
  const TrialReminderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trial = ref.watch(currentTrialAccessProvider);
    if (!trial.showTrialBanner) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final left = trial.remaining;
    final timeLeft = left.inHours >= 1
        ? l10n.trialTimeHours(left.inHours.clamp(1, 47))
        : l10n.trialTimeMinutes(left.inMinutes.clamp(1, 59));

    return Material(
      color: scheme.secondaryContainer,
      child: SafeArea(
        top: false,
        child: InkWell(
          onTap: () {
            showUnlockPaywallDialog(context);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                Icon(LucideIcons.hourglass, size: 18, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.trialBannerBody(timeLeft),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: AppFonts.fraunces,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.trialBannerCta,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: scheme.primary,
                    decorationThickness: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
