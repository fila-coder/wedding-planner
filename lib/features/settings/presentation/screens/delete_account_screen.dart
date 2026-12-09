import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Delete-account confirmation: explains that everything is deleted
/// forever, asks for an explicit confirmation, re-authenticates when
/// Firebase needs a fresh sign-in, then deletes all of the user's
/// Firestore data and the sign-in itself.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _passwordController = TextEditingController();
  bool _understood = false;
  bool _submitting = false;

  late final List<String> _providerIds;
  late final bool _hasPassword;
  late final bool _hasGoogle;
  late final bool _hasPhone;

  @override
  void initState() {
    super.initState();
    _providerIds =
        ref.read(authControllerProvider.notifier).currentUserProviderIds();
    _hasPassword = _providerIds.contains('password');
    _hasGoogle = _providerIds.contains('google.com');
    _hasPhone = _providerIds.contains('phone');
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  bool get _canDelete {
    if (!_understood || _submitting) return false;
    if (_hasPassword && _passwordController.text.isEmpty) return false;
    return true;
  }

  Future<void> _delete() async {
    setState(() => _submitting = true);
    final ok =
        await ref.read(authControllerProvider.notifier).deleteAccount(
              password: _hasPassword ? _passwordController.text : null,
              reauthenticateWithGoogle: !_hasPassword && _hasGoogle,
            );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      context.goNamed('welcome');
      return;
    }
    final action = ref.read(authControllerProvider);
    // Dismissed Google picker: no error, stay on this screen.
    if (action.status == AuthActionStatus.idle) return;
    final l10n = AppLocalizations.of(context);
    final String message;
    if (action.errorCode == 'requires-recent-login') {
      message = l10n.deleteAccountFreshLogin;
    } else if (action.errorCode == 'delete-data-failed') {
      message = l10n.deleteAccountDataFailed;
    } else if (action.errorCode == 'wrong-password') {
      message = l10n.deleteAccountWrongPassword;
    } else {
      message = action.errorMessage ?? l10n.errorGeneric;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deleteAccountTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 48,
              color: errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.deleteAccountWarning,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            CheckboxListTile(
              value: _understood,
              onChanged: (value) {
                setState(() => _understood = value ?? false);
              },
              title: Text(l10n.deleteAccountUnderstand),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            if (_hasPassword)
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.password,
                  helperText: l10n.deleteAccountPasswordHint,
                  prefixIcon: const Icon(Icons.lock_outlined),
                  border: const OutlineInputBorder(),
                ),
              )
            else if (_hasGoogle)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outlined),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.deleteAccountGoogleNote)),
                ],
              )
            else if (_hasPhone)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outlined),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.deleteAccountPhoneNote)),
                ],
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _canDelete ? _delete : null,
              style: FilledButton.styleFrom(
                backgroundColor: errorColor,
                foregroundColor: theme.colorScheme.onError,
              ),
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.deleteAccountDeleteButton),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _submitting ? null : () => context.pop(),
              child: Text(l10n.deleteAccountCancel),
            ),
          ],
        ),
      ),
    );
  }
}
