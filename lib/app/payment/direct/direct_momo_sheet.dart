import 'package:aog_hymns_app/app/payment/direct/cm_momo_phone.dart';
import 'package:aog_hymns_app/app/payment/direct/cm_momo_phone_formatter.dart';
import 'package:aog_hymns_app/app/payment/direct/direct_payments_client.dart';
import 'package:aog_hymns_app/app/payment/direct/payment_api_log.dart';
import 'package:aog_hymns_app/app/payment/payment_port.dart';
import 'package:aog_hymns_app/app/payment/payment_support_button.dart';
import 'package:aog_hymns_app/core/shared/widgets/app_progress_indicator.dart';
import 'package:aog_hymns_app/core/theme/app_fonts.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// In-app Mobile Money sheet — operator + phone; charge stays on the server.
Future<MoMoPurchaseDetails?> showDirectMoMoSheet(
  BuildContext context, {
  required DirectPaymentsClient client,
  String? formattedPrice,
}) {
  return showModalBottomSheet<MoMoPurchaseDetails>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) =>
        _DirectMoMoSheet(client: client, formattedPrice: formattedPrice),
  );
}

class _DirectMoMoSheet extends StatefulWidget {
  const _DirectMoMoSheet({required this.client, this.formattedPrice});

  final DirectPaymentsClient client;
  final String? formattedPrice;

  @override
  State<_DirectMoMoSheet> createState() => _DirectMoMoSheetState();
}

class _DirectMoMoSheetState extends State<_DirectMoMoSheet> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<MoMoProvider> _providers = [];
  String? _selectedGateway;
  bool _loadingProviders = true;
  String? _error;

  static const _maxSheetFraction = 0.88;

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadProviders() async {
    setState(() {
      _loadingProviders = true;
      _error = null;
    });
    try {
      final list = await widget.client.fetchProviders();
      if (!mounted) return;
      setState(() {
        _providers = list;
        _selectedGateway = list.isNotEmpty ? list.first.shortcode : null;
        _loadingProviders = false;
      });
    } on DirectPaymentsException catch (e, st) {
      paymentApiLog.recordFailure('momoSheet.loadProviders.exception', e, st, {
        'code': e.code,
      });
      if (!mounted) return;
      setState(() {
        _loadingProviders = false;
        _error = e.code;
      });
    } catch (e, st) {
      paymentApiLog.recordFailure('momoSheet.loadProviders.unexpected', e, st);
      if (!mounted) return;
      setState(() {
        _loadingProviders = false;
        _error = 'providers_failed';
      });
    }
  }

  MoMoProvider? get _selectedProvider {
    final gateway = _selectedGateway;
    if (gateway == null) return null;
    for (final p in _providers) {
      if (p.shortcode == gateway) return p;
    }
    return null;
  }

  void _submit() {
    final gateway = _selectedGateway;
    if (gateway == null || gateway.isEmpty) {
      setState(() => _error = 'providers_failed');
      return;
    }
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final normalized = CmMomoPhone.normalizeLocal(_phoneController.text);
    if (normalized == null) return;

    Navigator.of(context)
        .pop(MoMoPurchaseDetails(gateway: gateway, phoneNumber: normalized));
  }

  String? _phoneValidator(String? value, AppLocalizations l10n) {
    final gateway = _selectedGateway;
    if (gateway == null) return null;
    final result = CmMomoPhone.validate(
      value ?? '',
      gateway,
      operatorLabel: _selectedProvider?.name,
    );
    return switch (result.issue) {
      CmMomoPhoneIssue.invalidFormat => l10n.directMoMoInvalidPhone,
      CmMomoPhoneIssue.wrongOperator => l10n.directMoMoInvalidPhoneOperator(
        result.expectedOperator!,
      ),
      CmMomoPhoneIssue.none => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * _maxSheetFraction;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 8, 22, 16 + bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.directMoMoTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontFamily: AppFonts.fraunces,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.directMoMoSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.68),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (_loadingProviders)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: AppProgressIndicator()),
                )
              else if (_providers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      Text(
                        _error != null
                            ? _errorMessage(l10n, _error!)
                            : l10n.directMoMoNoProviders,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _loadProviders,
                        icon: const Icon(LucideIcons.refreshCw, size: 16),
                        label: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              else
                Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.directMoMoOperatorLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._providers.map(_operatorTile),
                      const SizedBox(height: 12),
                      Text(
                        l10n.directMoMoPhoneLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        inputFormatters: const [CmMomoPhoneInputFormatter()],
                        validator: (v) => _phoneValidator(v, l10n),
                        decoration: InputDecoration(
                          hintText:
                              CmMomoPhone.hintForGateway(
                                _selectedGateway ?? '',
                              ) ??
                              l10n.directMoMoPhoneHint,
                          prefixIcon: const Icon(LucideIcons.phone, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ],
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage(l10n, _error!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadingProviders || _providers.isEmpty
                    ? null
                    : _submit,
                icon: const Icon(LucideIcons.smartphone, size: 18),
                label: Text(_payButtonLabel(l10n)),
              ),
              const PaymentSupportButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _operatorTile(MoMoProvider p) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = _selectedGateway == p.shortcode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() {
            _selectedGateway = p.shortcode;
            _error = null;
            _formKey.currentState?.validate();
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  selected ? LucideIcons.circleCheck : LucideIcons.circle,
                  size: 20,
                  color: selected
                      ? scheme.primary
                      : scheme.onSurface.withValues(alpha: 0.4),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    p.name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _payButtonLabel(AppLocalizations l10n) {
    final price = widget.formattedPrice?.trim();
    if (price != null && price.isNotEmpty) {
      return l10n.directMoMoPayCtaWithAmount(price);
    }
    return l10n.directMoMoPayCta;
  }

  String _errorMessage(AppLocalizations l10n, String code) {
    return switch (code) {
      'auth_required' => l10n.authRequired,
      'invalid_phone' => l10n.directMoMoInvalidPhone,
      'phone_operator_mismatch' => l10n.directMoMoInvalidPhoneOperator(
        _selectedProvider?.name ?? 'MoMo',
      ),
      'providers_failed' => l10n.directMoMoProvidersFailed,
      _ => l10n.payWallPurchaseStartFailed,
    };
  }
}
