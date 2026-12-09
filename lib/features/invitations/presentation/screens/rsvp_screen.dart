import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../guests/domain/models/guest_rsvp_status.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/invitation.dart';
import '../providers/invitation_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Public RSVP page — works with an invitation code (no login required).
///
/// Designed to look like the invitation card guests see on the QR screen:
/// a warm hero card with the couple, date and city, then the RSVP form
/// underneath. When a guest opens it without signing in, the couple/date/
/// city come from the public snapshot stored on the invitation itself
/// (see Invitation.brideName etc.); when the couple is signed in, the live
/// wedding is used instead. Old invitations without a snapshot show the
/// guest name / message / photo only — create a new invitation to get the
/// full card for guests.
class RsvpScreen extends ConsumerStatefulWidget {
  const RsvpScreen({super.key, this.initialCode});

  final String? initialCode;

  @override
  ConsumerState<RsvpScreen> createState() => _RsvpScreenState();
}

class _RsvpScreenState extends ConsumerState<RsvpScreen> {
  late final TextEditingController _codeCtrl;
  final _nameCtrl = TextEditingController();
  final _plusCtrl = TextEditingController(text: '0');
  GuestRsvpStatus _status = GuestRsvpStatus.attending;
  bool _submitted = false;
  Invitation? _resolved;
  bool _lookupDone = false;
  String? _lookupError;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.initialCode ?? '');
    if (widget.initialCode != null && widget.initialCode!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _lookupCode());
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _plusCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookupCode() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _lookupDone = false;
      _lookupError = null;
      _resolved = null;
    });
    try {
      final inv =
          await ref.read(invitationRepositoryProvider).getByCode(code);
      if (!mounted) return;
      if (inv == null) {
        setState(() {
          _lookupDone = true;
          _lookupError = 'not_found';
        });
        return;
      }
      await ref.read(invitationControllerProvider.notifier).markOpened(inv);
      // Individual invitation (created for one registered guest): the
      // name is that guest's only — always lock it to guestName, even if
      // the field already held another name from a previous lookup.
      // General invitation (guestName == null): leave the typed name.
      if (inv.guestName != null) {
        _nameCtrl.text = inv.guestName!;
      }
      setState(() {
        _resolved = inv;
        _lookupDone = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _lookupDone = true;
        _lookupError = 'error';
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.rsvpCodeRequired)),
      );
      return;
    }
    // General invitation: anyone with the link may answer, but we must
    // know who answered, so a name is required. Individual invitation:
    // the answer is recorded under that one guest's name only, whatever
    // is typed (the field is locked to guestName in the form).
    final isIndividual = _resolved?.guestName != null;
    final responderName = isIndividual
        ? _resolved!.guestName
        : (_nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim());
    if (!isIndividual && responderName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.validationNameRequired)),
      );
      return;
    }
    final plus = int.tryParse(_plusCtrl.text.trim()) ?? 0;
    final ok = await ref.read(invitationControllerProvider.notifier).submitRsvp(
          code: code,
          rsvpStatus: _status,
          plusOnes: plus,
          responderName: responderName,
        );
    if (!mounted) return;
    if (ok) {
      final wasDuplicate =
          ref.read(invitationControllerProvider).wasDuplicate;
      if (wasDuplicate) {
        // Temporary wording, not an ARB key yet: Fili to correct or
        // confirm the Amharic, then it can move into the ARB files.
        final isAmharic =
            Localizations.localeOf(context).languageCode == 'am';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAmharic
                  ? 'ይህ ስም አስቀድሞ መልስ ሰጥቷል። መልሱ ተዘምኗል።'
                  : 'This name has already answered. Your answer was updated.',
            ),
          ),
        );
      }
      setState(() => _submitted = true);
    } else {
      final err = ref.read(invitationControllerProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            err == 'not_found' ? l10n.rsvpCodeInvalid : l10n.rsvpSubmitError,
          ),
        ),
      );
    }
  }

  void _changePlus(int delta) {
    final current = int.tryParse(_plusCtrl.text.trim()) ?? 0;
    final next = (current + delta).clamp(0, 20);
    setState(() => _plusCtrl.text = '$next');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final action = ref.watch(invitationControllerProvider);
    final wedding = ref.watch(currentWeddingProvider).valueOrNull;
    final invitation = _resolved;
    final coupleNames = wedding != null
        ? '${wedding.brideName} & ${wedding.groomName}'
        : (invitation != null &&
                invitation.brideName != null &&
                invitation.groomName != null)
            ? '${invitation.brideName} & ${invitation.groomName}'
            : null;
    final weddingDate = wedding?.weddingDate ?? invitation?.weddingDate;
    final city = wedding?.city ?? invitation?.city;
    final venueName = wedding?.venueName ?? invitation?.venueName;
    final photoUrl = invitation?.photoUrl;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.rsvpTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _HeroCard(
                l10n: l10n,
                theme: theme,
                coupleNames: coupleNames,
                weddingDate: weddingDate,
                city: city,
                venueName: venueName,
                guestName: invitation?.guestName,
                message: invitation?.message,
                photoUrl: photoUrl,
                lookingUp: !_lookupDone &&
                    _codeCtrl.text.trim().isNotEmpty &&
                    invitation == null &&
                    _lookupError == null,
              ),
              if (_lookupDone && _lookupError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _lookupError == 'not_found'
                      ? l10n.rsvpCodeInvalid
                      : l10n.rsvpSubmitError,
                  style: TextStyle(color: theme.colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              if (_submitted)
                _ThankYouCard(l10n: l10n, theme: theme, coupleNames: coupleNames)
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.rsvpSubtitle,
                          style: theme.textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _codeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: l10n.rsvpCode,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: _lookupCode,
                            ),
                          ),
                          onSubmitted: (_) => _lookupCode(),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _nameCtrl,
                          // Individual invitation: locked to that guest.
                          // General invitation: the guest types their own name.
                          enabled: invitation?.guestName == null,
                          decoration: InputDecoration(
                            labelText: l10n.rsvpYourName,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.guestRsvpStatus,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            GuestRsvpStatus.attending,
                            GuestRsvpStatus.declined,
                            GuestRsvpStatus.maybe,
                          ]
                              .map(
                                (s) => ChoiceChip(
                                  label: Text(_rsvpLabel(l10n, s)),
                                  selected: _status == s,
                                  onSelected: (_) =>
                                      setState(() => _status = s),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.guestPlusOnes,
                                style: theme.textTheme.bodyLarge,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => _changePlus(-1),
                            ),
                            SizedBox(
                              width: 56,
                              child: TextField(
                                controller: _plusCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => _changePlus(1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: action.isLoading ? null : _submit,
                          child: action.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.rsvpSubmit),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                AppConstants.developedBy,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.l10n,
    required this.theme,
    required this.coupleNames,
    required this.weddingDate,
    required this.city,
    required this.venueName,
    required this.guestName,
    required this.message,
    required this.photoUrl,
    required this.lookingUp,
  });

  final AppLocalizations l10n;
  final ThemeData theme;
  final String? coupleNames;
  final DateTime? weddingDate;
  final String? city;
  final String? venueName;
  final String? guestName;
  final String? message;
  final String? photoUrl;
  final bool lookingUp;

  @override
  Widget build(BuildContext context) {
    final onCard = theme.colorScheme.onPrimaryContainer;
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.favorite, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              l10n.invitationCardHeading,
              style: theme.textTheme.titleMedium?.copyWith(color: onCard),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            if (coupleNames != null)
              Text(
                coupleNames!,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: onCard,
                ),
                textAlign: TextAlign.center,
              ),
            if (weddingDate != null) ...[
              const SizedBox(height: 8),
              Text(
                MaterialLocalizations.of(context)
                    .formatFullDate(weddingDate!),
                style: theme.textTheme.bodyLarge?.copyWith(color: onCard),
                textAlign: TextAlign.center,
              ),
            ],
            if (city != null || venueName != null) ...[
              const SizedBox(height: 4),
              Text(
                [
                  if (city != null) city,
                  if (venueName != null && venueName!.isNotEmpty) venueName,
                ].join(' \u00b7 '),
                style: theme.textTheme.bodyMedium?.copyWith(color: onCard),
                textAlign: TextAlign.center,
              ),
            ],
            if (guestName != null) ...[
              const SizedBox(height: 12),
              Text(
                '${l10n.invitationForGuest}: $guestName',
                style: theme.textTheme.titleSmall?.copyWith(color: onCard),
                textAlign: TextAlign.center,
              ),
            ],
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: onCard, fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ],
            if (photoUrl != null && photoUrl!.isNotEmpty) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  photoUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ],
            if (lookingUp) ...[
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThankYouCard extends StatelessWidget {
  const _ThankYouCard({
    required this.l10n,
    required this.theme,
    required this.coupleNames,
  });

  final AppLocalizations l10n;
  final ThemeData theme;
  final String? coupleNames;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.check_circle,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.rsvpThankYou,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (coupleNames != null) ...[
              const SizedBox(height: 8),
              Text(
                coupleNames!,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _rsvpLabel(AppLocalizations l10n, GuestRsvpStatus s) {
  switch (s) {
    case GuestRsvpStatus.pending:
      return l10n.guestRsvpPending;
    case GuestRsvpStatus.attending:
      return l10n.guestRsvpAttending;
    case GuestRsvpStatus.declined:
      return l10n.guestRsvpDeclined;
    case GuestRsvpStatus.maybe:
      return l10n.guestRsvpMaybe;
  }
}
