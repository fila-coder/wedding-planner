import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/responder_name.dart';
import '../../../guests/domain/models/guest.dart';
import '../../../guests/domain/models/guest_rsvp_status.dart';
import '../../../guests/domain/models/guest_side.dart';
import '../../../guests/presentation/providers/guest_provider.dart';
import '../../../notifications/domain/models/notification_type.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../data/repositories/firestore_invitation_repository.dart';
import '../../domain/models/invitation.dart';
import '../../domain/models/invitation_status.dart';
import '../../domain/models/rsvp_response.dart';
import '../../domain/repositories/invitation_repository.dart';

final invitationRepositoryProvider = Provider<InvitationRepository>((ref) {
  return FirestoreInvitationRepository();
});

final weddingInvitationsProvider = FutureProvider<List<Invitation>>((
  ref,
) async {
  final wedding = await ref.watch(currentWeddingProvider.future);
  if (wedding == null) return const [];
  return ref.watch(invitationRepositoryProvider).getInvitations(wedding.id);
});

final invitationByCodeProvider = FutureProvider.family<Invitation?, String>((
  ref,
  code,
) async {
  if (code.trim().isEmpty) return null;
  return ref.watch(invitationRepositoryProvider).getByCode(code);
});

/// Every saved answer for one general invitation, oldest first.
final invitationResponsesProvider =
    FutureProvider.family<List<RsvpResponse>, String>((ref, invitationId) {
      return ref.watch(invitationRepositoryProvider).getResponses(invitationId);
    });

/// Every saved answer to any general invitation of the current wedding.
final weddingRsvpResponsesProvider = FutureProvider<List<RsvpResponse>>((
  ref,
) async {
  final invites = await ref.watch(weddingInvitationsProvider.future);
  final all = <RsvpResponse>[];
  for (final inv in invites) {
    // Only general invitations store answers here; individual answers
    // live on the invitation document itself.
    if (inv.guestName != null) continue;
    all.addAll(
      await ref.watch(invitationRepositoryProvider).getResponses(inv.id),
    );
  }
  all.sort(
    (a, b) =>
        (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
  );
  return all;
});

String generateInviteCode({int length = 8}) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final rnd = Random.secure();
  return List.generate(length, (_) => chars[rnd.nextInt(chars.length)]).join();
}

/// Marker on guest rows created from a general-invitation answer, so the
/// couple can tell them apart from guests they added themselves. The
/// Firestore rules for public guest-row creation require this exact value.
const generalGuestNote = 'From general invitation link';

/// Guest row created from one general-invitation answer: the responder's
/// name and the status they chose. Side is `both` — a general link does
/// not say which family the responder belongs to — and there is no phone
/// or email, because the RSVP form does not ask for them. This row is what
/// makes the Guests page counts (total / attending / headcount) move when
/// a general answer arrives, and the row itself shows the name + status
/// in the guest list.
Guest generalGuestForResponse({
  required String weddingId,
  required String responderName,
  required GuestRsvpStatus status,
  int plusOnes = 0,
}) {
  return Guest(
    id: '',
    weddingId: weddingId,
    name: responderName.trim(),
    side: GuestSide.both,
    rsvpStatus: status,
    plusOnes: plusOnes,
    notes: generalGuestNote,
    responderKey: normalizeResponderName(responderName),
  );
}

enum InvitationActionStatus { idle, loading, success, error }

class InvitationActionState {
  const InvitationActionState({
    this.status = InvitationActionStatus.idle,
    this.errorMessage,
    this.lastCreatedCode,
    this.wasDuplicate = false,
  });

  final InvitationActionStatus status;
  final String? errorMessage;
  final String? lastCreatedCode;

  /// The last successful RSVP submission came from a name that had
  /// already answered this invitation, so it updated the existing
  /// answer instead of adding a duplicate row.
  final bool wasDuplicate;

  bool get isLoading => status == InvitationActionStatus.loading;

  InvitationActionState copyWith({
    InvitationActionStatus? status,
    String? errorMessage,
    String? lastCreatedCode,
    bool? wasDuplicate,
    bool clearError = false,
  }) {
    return InvitationActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastCreatedCode: lastCreatedCode ?? this.lastCreatedCode,
      wasDuplicate: wasDuplicate ?? this.wasDuplicate,
    );
  }
}

class InvitationController extends Notifier<InvitationActionState> {
  @override
  InvitationActionState build() => const InvitationActionState();

  InvitationRepository get _repo => ref.read(invitationRepositoryProvider);

  Future<Invitation?> createForGuest(
    Guest guest, {
    String? message,
    String? photoUrl,
  }) async {
    state = state.copyWith(
      status: InvitationActionStatus.loading,
      clearError: true,
    );
    try {
      final wedding = await ref.read(currentWeddingProvider.future);
      if (wedding == null) return null;
      final code = generateInviteCode();
      final invitation = await _repo.createInvitation(
        Invitation(
          id: '',
          weddingId: wedding.id,
          ownerId: wedding.ownerId,
          code: code,
          status: InvitationStatus.draft,
          guestId: guest.id,
          guestName: guest.name,
          message: message,
          photoUrl: photoUrl,
          brideName: wedding.brideName,
          groomName: wedding.groomName,
          weddingDate: wedding.weddingDate,
          city: wedding.city,
          venueName: wedding.venueName,
        ),
      );
      state = state.copyWith(
        status: InvitationActionStatus.success,
        lastCreatedCode: invitation.code,
      );
      ref.invalidate(weddingInvitationsProvider);
      return invitation;
    } catch (e) {
      state = state.copyWith(
        status: InvitationActionStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<Invitation?> createGeneral({String? message, String? photoUrl}) async {
    state = state.copyWith(
      status: InvitationActionStatus.loading,
      clearError: true,
    );
    try {
      final wedding = await ref.read(currentWeddingProvider.future);
      if (wedding == null) return null;
      final code = generateInviteCode();
      final invitation = await _repo.createInvitation(
        Invitation(
          id: '',
          weddingId: wedding.id,
          ownerId: wedding.ownerId,
          code: code,
          status: InvitationStatus.draft,
          message: message,
          photoUrl: photoUrl,
          brideName: wedding.brideName,
          groomName: wedding.groomName,
          weddingDate: wedding.weddingDate,
          city: wedding.city,
          venueName: wedding.venueName,
        ),
      );
      state = state.copyWith(
        status: InvitationActionStatus.success,
        lastCreatedCode: invitation.code,
      );
      ref.invalidate(weddingInvitationsProvider);
      return invitation;
    } catch (e) {
      state = state.copyWith(
        status: InvitationActionStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<bool> markSent(Invitation invitation) async {
    try {
      await _repo.updateStatus(
        invitationId: invitation.id,
        status: InvitationStatus.sent,
      );
      ref.invalidate(weddingInvitationsProvider);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mark invitation opened when guest views the RSVP form (if still draft/sent).
  Future<void> markOpened(Invitation invitation) async {
    if (invitation.status == InvitationStatus.responded) return;
    if (invitation.status == InvitationStatus.opened) return;
    try {
      await _repo.updateStatus(
        invitationId: invitation.id,
        status: InvitationStatus.opened,
      );
      ref.invalidate(weddingInvitationsProvider);
    } catch (_) {}
  }

  /// Public RSVP submission (no auth required).
  Future<bool> submitRsvp({
    required String code,
    required GuestRsvpStatus rsvpStatus,
    int plusOnes = 0,
    String? responderName,
  }) async {
    state = state.copyWith(
      status: InvitationActionStatus.loading,
      clearError: true,
      wasDuplicate: false,
    );
    try {
      final invitation = await _repo.getByCode(code);
      if (invitation == null) {
        state = state.copyWith(
          status: InvitationActionStatus.error,
          errorMessage: 'not_found',
        );
        return false;
      }

      // Duplicate check (general invitations only): this name was the
      // most recent answerer on this invitation, so submitting again
      // updates that answer instead of adding a duplicate row. This
      // only catches the name that answered last — the document-ID
      // dedup in the repositories catches every repeat, whatever
      // order the answers arrived in.
      final wasDuplicate =
          invitation.guestName == null &&
          responderName != null &&
          responderName.trim().isNotEmpty &&
          invitation.status == InvitationStatus.responded &&
          invitation.responderName != null &&
          normalizeResponderName(invitation.responderName!) ==
              normalizeResponderName(responderName);

      // Update linked guest if present. A signed-out guest's update can
      // be denied by the Firestore rules if they are not yet published;
      // the answer below must still save, so a failed guest update is
      // logged and skipped instead of failing the whole submission.
      if (invitation.guestId != null && invitation.guestId!.isNotEmpty) {
        try {
          final guests = await ref
              .read(guestRepositoryProvider)
              .getGuests(invitation.weddingId);
          final match = guests.where((g) => g.id == invitation.guestId);
          if (match.isNotEmpty) {
            final guest = match.first;
            await ref
                .read(guestRepositoryProvider)
                .updateGuest(
                  guest.copyWith(rsvpStatus: rsvpStatus, plusOnes: plusOnes),
                );
            ref.invalidate(weddingGuestsProvider);
          }
        } catch (e) {
          debugPrint('RSVP linked-guest update failed: $e');
        }
      }

      // General invitation (no registered guest): save this answer as its
      // own document, so the next guest's answer does not overwrite it.
      // Individual invitations skip this — one guest, one answer, kept
      // on the invitation document by updateStatus below.
      if (invitation.guestName == null &&
          responderName != null &&
          responderName.trim().isNotEmpty) {
        await _repo.addResponse(
          RsvpResponse(
            id: '',
            invitationId: invitation.id,
            weddingId: invitation.weddingId,
            responderName: responderName.trim(),
            status: rsvpStatus,
            plusOnes: plusOnes,
          ),
        );
        // Add a guest row for this answer, so the Guests page counts
        // move and the responder's name + status appear in the list.
        // Keyed by responder name: a second answer updates the same
        // row instead of adding a duplicate. If the guest write is
        // denied (rules not published yet), the answer above is
        // already saved; log and continue.
        try {
          await ref
              .read(guestRepositoryProvider)
              .upsertGeneralGuest(
                generalGuestForResponse(
                  weddingId: invitation.weddingId,
                  responderName: responderName.trim(),
                  status: rsvpStatus,
                  plusOnes: plusOnes,
                ),
              );
          ref.invalidate(weddingGuestsProvider);
        } catch (e) {
          debugPrint('General RSVP guest row failed: $e');
        }
      }

      await _repo.updateStatus(
        invitationId: invitation.id,
        status: InvitationStatus.responded,
        respondedStatus: rsvpStatus.firestoreValue,
        responderName: responderName,
        plusOnes: plusOnes,
      );

      // Notify wedding owner (couple) if we can resolve wedding.ownerId.
      try {
        final wedding = await ref.read(currentWeddingProvider.future);
        // Prefer wedding from invitation weddingId via provider is current user's only.
        // Notify current wedding owner only when signed in as owner — for public RSVP
        // we still try if wedding is loaded.
        if (wedding != null && wedding.id == invitation.weddingId) {
          await ref
              .read(notificationControllerProvider.notifier)
              .notifyUser(
                userId: wedding.ownerId,
                type: NotificationType.rsvpUpdate,
                title: invitation.guestName ?? responderName ?? 'Guest',
                body: 'RSVP: ${rsvpStatus.firestoreValue}',
                relatedId: invitation.id,
                pushRoute: '/rsvp-dashboard',
              );
        }
      } catch (_) {}

      state = state.copyWith(
        status: InvitationActionStatus.success,
        wasDuplicate: wasDuplicate,
      );
      ref.invalidate(weddingInvitationsProvider);
      ref.invalidate(weddingRsvpResponsesProvider);
      ref.invalidate(weddingGuestsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: InvitationActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final invitationControllerProvider =
    NotifierProvider<InvitationController, InvitationActionState>(
      InvitationController.new,
    );

class RsvpSummary {
  const RsvpSummary({
    required this.invitationsTotal,
    required this.responded,
    required this.pending,
    required this.opened,
    required this.attending,
    required this.declined,
    required this.maybe,
    required this.guestAttending,
    required this.guestPending,
    required this.guestDeclined,
    required this.headcount,
  });

  final int invitationsTotal;
  final int responded;
  final int pending;
  final int opened;
  final int attending;
  final int declined;
  final int maybe;
  final int guestAttending;
  final int guestPending;
  final int guestDeclined;
  final int headcount;
}

final rsvpSummaryProvider = Provider<RsvpSummary>((ref) {
  final invites = ref.watch(weddingInvitationsProvider).valueOrNull ?? const [];
  final guests = ref.watch(weddingGuestsProvider).valueOrNull ?? const [];

  int responded = 0, pending = 0, opened = 0;
  int attending = 0, declined = 0, maybe = 0;
  for (final i in invites) {
    switch (i.status) {
      case InvitationStatus.responded:
        responded++;
      case InvitationStatus.opened:
        opened++;
      case InvitationStatus.draft:
      case InvitationStatus.sent:
        pending++;
    }
    switch (i.respondedStatus) {
      case 'attending':
        attending++;
      case 'declined':
        declined++;
      case 'maybe':
        maybe++;
    }
  }

  final guestAttending =
      guests.where((g) => g.rsvpStatus == GuestRsvpStatus.attending).length;
  final guestPending =
      guests.where((g) => g.rsvpStatus == GuestRsvpStatus.pending).length;
  final guestDeclined =
      guests.where((g) => g.rsvpStatus == GuestRsvpStatus.declined).length;
  final headcount = guests
      .where((g) => g.rsvpStatus == GuestRsvpStatus.attending)
      .fold<int>(0, (sum, g) => sum + 1 + g.plusOnes);

  return RsvpSummary(
    invitationsTotal: invites.length,
    responded: responded,
    pending: pending,
    opened: opened,
    attending: attending,
    declined: declined,
    maybe: maybe,
    guestAttending: guestAttending,
    guestPending: guestPending,
    guestDeclined: guestDeclined,
    headcount: headcount,
  );
});
