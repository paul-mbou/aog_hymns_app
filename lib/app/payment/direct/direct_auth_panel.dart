import 'dart:async';

import 'package:aog_hymns_app/app/payment/direct/direct_google_auth.dart';
import 'package:aog_hymns_app/core/shared/widgets/app_progress_indicator.dart';
import 'package:aog_hymns_app/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

/// Signed-in status on the direct paywall (sign-in runs from the unlock funnel).
class DirectAuthPanel extends StatefulWidget {
  const DirectAuthPanel({super.key});

  @override
  State<DirectAuthPanel> createState() => _DirectAuthPanelState();
}

class _DirectAuthPanelState extends State<DirectAuthPanel> {
  final DirectGoogleAuth _auth = DirectGoogleAuth();
  bool _busy = false;
  String? _error;
  User? _user;

  @override
  void initState() {
    super.initState();
    _user = _auth.currentUser;
    _auth.authStateChanges.listen((user) {
      if (mounted) setState(() => _user = user);
    });
  }

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _auth.signOut();
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.directAuthFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final email = user.email?.trim();

    return Column(
      children: [
        Text(
          email != null && email.isNotEmpty
              ? l10n.directAuthSignedInAs(email)
              : l10n.directAuthSignedIn,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : () => unawaited(_signOut()),
          child: _busy
              ? AppProgressIndicator(
                  size: 18,
                  strokeWidth: 2,
                  color: scheme.primary,
                )
              : Text(l10n.directAuthSignOut),
        ),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.error, fontSize: 12),
          ),
        ],
      ],
    );
  }
}
