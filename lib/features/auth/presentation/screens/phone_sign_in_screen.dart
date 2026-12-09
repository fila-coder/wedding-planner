import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:wedding_planner_ethiopia/core/utils/ethiopian_phone.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_provider.dart';

/// Phone sign-in: enter an Ethiopian mobile number, receive an SMS
/// code, enter the code. New users continue to role selection.
class PhoneSignInScreen extends ConsumerStatefulWidget {
  const PhoneSignInScreen({super.key});

  @override
  ConsumerState<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends ConsumerState<PhoneSignInScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  String? _verificationId;
  String? _phoneNumber;
  String? _localError;
  bool _sending = false;
  bool _verifying = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _goHome(AppUser user) {
    switch (user.role) {
      case UserRole.vendor:
        context.go('/vendor-dashboard');
      case UserRole.admin:
        context.go('/admin');
      case UserRole.couple:
        context.go('/dashboard');
    }
  }

  void _handleSignedIn(ProviderSignInResult result) {
    if (!mounted) return;
    if (result.isNewUser) {
      context.go('/choose-role');
    } else {
      _goHome(result.user);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _sendCode() async {
    final l10n = AppLocalizations.of(context);
    final normalized =
        normalizeEthiopianPhoneNumber(_phoneController.text);
    if (normalized == null) {
      setState(() => _localError = l10n.authInvalidPhone);
      return;
    }
    setState(() {
      _localError = null;
      _sending = true;
    });
    final verificationId = await ref
        .read(authControllerProvider.notifier)
        .requestPhoneCode(
          phoneNumber: normalized,
          onAutoVerified: _handleSignedIn,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    if (verificationId == null) {
      final msg = ref.read(authControllerProvider).errorMessage;
      _showError(msg ?? l10n.authErrorGeneric);
      return;
    }
    setState(() {
      _verificationId = verificationId;
      _phoneNumber = normalized;
    });
  }

  Future<void> _verifyCode() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.trim();
    if (code.length != 6) {
      setState(() => _localError = l10n.authInvalidCode);
      return;
    }
    setState(() {
      _localError = null;
      _verifying = true;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .verifySmsCode(
          verificationId: _verificationId ?? '',
          smsCode: code,
        );
    if (!mounted) return;
    setState(() => _verifying = false);
    if (result == null) {
      final msg = ref.read(authControllerProvider).errorMessage;
      _showError(msg ?? l10n.authErrorGeneric);
      return;
    }
    _handleSignedIn(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final codeStep = _verificationId != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authContinueWithPhone)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              if (!codeStep) ...[
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _sendCode(),
                  decoration: InputDecoration(
                    labelText: l10n.authPhoneNumber,
                    hintText: l10n.authPhoneExample,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (_localError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _localError!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _sending ? null : _sendCode,
                  child: _sending
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.authSendCode),
                ),
              ] else ...[
                Text(
                  l10n.authCodeSent,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _phoneNumber ?? '',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _verifyCode(),
                  decoration: InputDecoration(
                    labelText: l10n.authVerificationCode,
                    prefixIcon: const Icon(Icons.sms_outlined),
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (_localError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _localError!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _verifying ? null : _verifyCode,
                  child: _verifying
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.authVerifyCode),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _sending ? null : _sendCode,
                  child: Text(l10n.authResendCode),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
