import 'package:aog_hymns_app/app/payment/momo_wait_phase.dart';
import 'package:aog_hymns_app/app/payment/payment_port.dart';
import 'package:aog_hymns_app/app/payment/payment_provider.dart';
import 'package:aog_hymns_app/app/payment/payment_support_button.dart';
import 'package:aog_hymns_app/core/shared/widgets/app_progress_indicator.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Blocking overlay: hymns stay visible behind a dim barrier.
class UnlockPaywallGate extends StatelessWidget {
  const UnlockPaywallGate({super.key});

  @override
  Widget build(BuildContext context) {
    return const PopScope(
      canPop: false,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ModalBarrier(dismissible: false, color: Color(0x8A1A120C)),
          SafeArea(
            child: Align(
              alignment: Alignment.center,
              child: UnlockPaywallDialog(canDismiss: false),
            ),
          ),
        ],
      ),
    );
  }
}

/// Optional unlock sheet (Settings / trial banner). Back and barrier dismiss.
Future<void> showUnlockPaywallDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: const Color(0x8A1A120C),
    builder: (dialogContext) => const UnlockPaywallDialog(canDismiss: true),
  );
}

void showUnlockSuccessDialog(BuildContext context, {VoidCallback? onContinue}) {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black26,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: theme.dialogTheme.backgroundColor ?? scheme.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.circleCheck,
                size: 60,
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.paymentSuccessTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontFamily: AppFonts.fraunces,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.paymentSuccessBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.55),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    onContinue?.call();
                  },
                  child: Text(l10n.paymentSuccessContinue),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

bool _blockPaywallBackNavigation(PurchaseState purchaseState) {
  return purchaseState.isAuthenticating ||
      purchaseState.isPurchasing ||
      purchaseState.isRestoring;
}

/// Compact unlock card. [canDismiss] adds a close control for optional entry.
class UnlockPaywallDialog extends ConsumerStatefulWidget {
  const UnlockPaywallDialog({super.key, this.canDismiss = true});

  final bool canDismiss;

  @override
  ConsumerState<UnlockPaywallDialog> createState() =>
      _UnlockPaywallDialogState();
}

class _UnlockPaywallDialogState extends ConsumerState<UnlockPaywallDialog> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final purchaseState = ref.watch(purchaseProvider);
    final port = ref.watch(paymentPortProvider);
    final authReady = ref.watch(purchaseActionsEnabledProvider);
    final canPurchase = authReady.value ?? port.purchaseActionsEnabledNow;
    final canTapPurchase =
        purchaseState.isStoreAvailable &&
        !purchaseState.isBusy &&
        (!purchaseState.usesStoreSheet ||
            (canPurchase && purchaseState.formattedPrice != null));
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    ref.listen(purchaseProvider, (previous, next) {
      if (next.hasPremiumAccess && widget.canDismiss && context.mounted) {
        Navigator.of(context).maybePop();
      }
    });

    final blockBack = _blockPaywallBackNavigation(purchaseState);
    final canPop = widget.canDismiss && !blockBack;

    return PopScope(
      canPop: canPop,
      child: Dialog(
        backgroundColor: theme.dialogTheme.backgroundColor ?? scheme.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.14)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AbsorbPointer(
                  absorbing: purchaseState.isBusy,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.canDismiss && !blockBack)
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .closeButtonTooltip,
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(LucideIcons.x, size: 20),
                          ),
                        )
                      else
                        const SizedBox(height: 8),
                      if (purchaseState.hasPremiumAccess)
                        ..._alreadyUnlockedContent(context, l10n, theme, scheme)
                      else ...[
                        Icon(
                          LucideIcons.bookOpen,
                          size: 44,
                          color: scheme.primary,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.payWallTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontFamily: AppFonts.fraunces,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.payWallBody,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                            color: scheme.onSurface.withValues(alpha: 0.68),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (purchaseState.formattedPrice != null) ...[
                          const SizedBox(height: 18),
                          Text(
                            purchaseState.formattedPrice!,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontFamily: AppFonts.fraunces,
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        if (!purchaseState.isStoreAvailable) ...[
                          const SizedBox(height: 14),
                          Text(
                            l10n.payWallStoreUnavailable,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ] else if (purchaseState.errorMessage != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            _errorMessage(l10n, purchaseState.errorMessage!),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        Builder(
                          builder: (context) {
                            final extras = ref
                                .read(paymentPortProvider)
                                .unlockExtras(context);
                            if (extras == null) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: extras,
                            );
                          },
                        ),
                        if (purchaseState.isStoreAvailable) ...[
                          const SizedBox(height: 20),
                          if (purchaseState.isPurchasing &&
                              !purchaseState.usesStoreSheet &&
                              purchaseState.purchaseSecondsLeft != null) ...[
                            Icon(
                              _momoWaitIcon(purchaseState.momoWaitPhase),
                              size: 32,
                              color: scheme.primary.withValues(alpha: 0.85),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _momoWaitBody(l10n, purchaseState.momoWaitPhase),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                                color: scheme.onSurface.withValues(alpha: 0.78),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _momoWaitTimeLine(
                                l10n,
                                purchaseState.momoWaitPhase,
                                purchaseState.purchaseSecondsLeft!,
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value:
                                    purchaseState.purchaseSecondsLeft! /
                                    momoChargeWaitTimeout.inSeconds,
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: !canTapPurchase
                                  ? null
                                  : () => ref
                                        .read(purchaseProvider.notifier)
                                        .buyPremium(context),
                              icon: purchaseState.isBusy
                                  ? const AppProgressIndicator(
                                      size: 18,
                                      strokeWidth: 2.2,
                                    )
                                  : const Icon(
                                      LucideIcons.shoppingBag,
                                      size: 18,
                                    ),
                              label: Text(
                                purchaseState.isAuthenticating
                                    ? l10n.payWallAuthenticating
                                    : purchaseState.isPurchasing
                                    ? (purchaseState.usesStoreSheet
                                          ? l10n.paymentProcessing
                                          : _momoWaitButtonLabel(
                                              l10n,
                                              purchaseState.momoWaitPhase,
                                              purchaseState.purchaseSecondsLeft,
                                            ))
                                    : l10n.payWallPurchase,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(l10n.payWallAlreadyPurchased),
                            TextButton(
                              onPressed: purchaseState.isBusy
                                  ? null
                                  : () => ref
                                        .read(purchaseProvider.notifier)
                                        .restorePurchases(context),
                              child: Text(
                                purchaseState.isRestoring
                                    ? l10n.payWallRestoreInProgress
                                    : l10n.payWallRestore,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (!purchaseState.hasPremiumAccess)
                  const PaymentSupportButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _alreadyUnlockedContent(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme scheme,
  ) {
    return [
      const Icon(LucideIcons.circleCheck, size: 52, color: Color(0xFF1E8E3E)),
      const SizedBox(height: 16),
      Text(
        l10n.payWallAlreadyUnlockedTitle,
        style: theme.textTheme.titleLarge?.copyWith(
          fontFamily: AppFonts.fraunces,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 10),
      Text(
        l10n.payWallAlreadyUnlockedBody,
        style: theme.textTheme.bodyMedium?.copyWith(
          height: 1.45,
          color: scheme.onSurface.withValues(alpha: 0.68),
        ),
        textAlign: TextAlign.center,
      ),
      if (widget.canDismiss) ...[
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(l10n.payWallAlreadyUnlockedClose),
          ),
        ),
      ],
    ];
  }

  String _errorMessage(AppLocalizations l10n, String code) {
    return switch (code) {
      'auth_required' => l10n.authRequired,
      'direct_auth_failed' => l10n.directAuthFailed,
      'device_limit' => l10n.deviceLimit,
      'product_not_found' => l10n.payWallProductNotFound,
      'product_load_failed' => l10n.payWallProductLoadError,
      'purchase_start_failed' => l10n.payWallPurchaseStartFailed,
      'charge_failed' => l10n.payWallPurchaseStartFailed,
      'purchase_failed' => l10n.payWallPurchaseFailed,
      'purchase_cancelled' => l10n.directMoMoCancelled,
      'purchase_timeout' => l10n.directMoMoTimeout,
      'payment_unreachable' => l10n.directMoMoUnreachable,
      'restore_failed' => l10n.payWallRestoreFailed,
      'invalid_phone' => l10n.directMoMoInvalidPhone,
      'phone_operator_mismatch' => l10n.directMoMoInvalidPhoneOperator('MoMo'),
      'providers_failed' => l10n.directMoMoProvidersFailed,
      'momo_details_required' => l10n.payWallPurchaseStartFailed,
      _ => code,
    };
  }

  IconData _momoWaitIcon(MoMoWaitPhase? phase) {
    return switch (phase) {
      MoMoWaitPhase.initiating => LucideIcons.send,
      MoMoWaitPhase.verifying => LucideIcons.badgeCheck,
      MoMoWaitPhase.awaitingUssd || null => LucideIcons.smartphone,
    };
  }

  String _momoWaitBody(AppLocalizations l10n, MoMoWaitPhase? phase) {
    return switch (phase) {
      MoMoWaitPhase.initiating => l10n.directMoMoWaitInitiating,
      MoMoWaitPhase.verifying => l10n.directMoMoWaitVerifying,
      MoMoWaitPhase.awaitingUssd || null => l10n.directMoMoWaitUssd,
    };
  }

  String _momoWaitTimeLine(
    AppLocalizations l10n,
    MoMoWaitPhase? phase,
    int secondsLeft,
  ) {
    final time = formatPurchaseCountdown(secondsLeft);
    return switch (phase) {
      MoMoWaitPhase.initiating => time,
      MoMoWaitPhase.verifying => l10n.directMoMoWaitVerifyingTime(time),
      MoMoWaitPhase.awaitingUssd || null => l10n.directMoMoWaitUssdTime(time),
    };
  }

  String _momoWaitButtonLabel(
    AppLocalizations l10n,
    MoMoWaitPhase? phase,
    int? secondsLeft,
  ) {
    return switch (phase) {
      MoMoWaitPhase.initiating => l10n.directMoMoWaitInitiatingShort,
      MoMoWaitPhase.verifying =>
        secondsLeft != null
            ? l10n.directMoMoWaitVerifyingTime(
                formatPurchaseCountdown(secondsLeft),
              )
            : l10n.directMoMoWaitVerifyingShort,
      MoMoWaitPhase.awaitingUssd || null =>
        secondsLeft != null
            ? formatPurchaseCountdown(secondsLeft)
            : l10n.directMoMoConfirmOnPhone,
    };
  }
}
