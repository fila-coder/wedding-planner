import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/user_role.dart';
import '../providers/auth_provider.dart';

/// First-time setup for a user who signed in with Google or a phone
/// number and has no profile yet: pick a name and a role, then
/// continue to the matching home screen.
class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  UserRole _selectedRole = UserRole.couple;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final name = ref.read(currentUserProvider)?.displayName ?? '';
    _nameController = TextEditingController(text: name);
  }

  @override
  void dispose() {
    _nameController.dispose();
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final user = await ref.read(authControllerProvider.notifier).completeProfile(
          role: _selectedRole,
          displayName: _nameController.text,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (user == null) {
      final msg = ref.read(authControllerProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg ?? AppLocalizations.of(context).authErrorGeneric),
        ),
      );
      return;
    }
    _goHome(user);
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final loading = _submitting || authState.isLoading;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.authChooseRoleTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Text(
                  l10n.authChooseRoleTitle,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.displayName,
                    prefixIcon: const Icon(Icons.person_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.validationNameRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.selectRole,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SegmentedButton<UserRole>(
                  segments: [
                    ButtonSegment(
                      value: UserRole.couple,
                      label: Text(l10n.roleCouple),
                      icon: const Icon(Icons.favorite_outline),
                    ),
                    ButtonSegment(
                      value: UserRole.vendor,
                      label: Text(l10n.roleVendor),
                      icon: const Icon(Icons.storefront_outlined),
                    ),
                  ],
                  selected: {_selectedRole},
                  onSelectionChanged: (set) {
                    setState(() => _selectedRole = set.first);
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.authFinishSetup),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: loading ? null : _signOut,
                  child: Text(l10n.signOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
