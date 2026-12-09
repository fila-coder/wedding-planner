import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/core/utils/responder_name.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest_rsvp_status.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/repositories/guest_repository.dart';
import 'package:wedding_planner_ethiopia/features/guests/presentation/providers/guest_provider.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation_status.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/rsvp_response.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/repositories/invitation_repository.dart';
import 'package:wedding_planner_ethiopia/features/invitations/presentation/providers/invitation_provider.dart';
import 'package:wedding_planner_ethiopia/features/wedding/presentation/providers/wedding_provider.dart';

/// Invitation store that keys answers by responder name, like the real
/// Firestore repository does with document IDs.
class _DocIdInvitationRepository implements InvitationRepository {
  _DocIdInvitationRepository(Map<String, Invitation> byCode)
      : _byCode = Map.of(byCode);

  final Map<String, Invitation> _byCode;
  final Map<String, RsvpResponse> responsesByDocId = {};

  @override
  Future<List<Invitation>> getInvitations(String weddingId) async =>
      const [];

  @override
  Future<Invitation?> getByCode(String code) async => _byCode[code];

  @override
  Future<Invitation> createInvitation(Invitation invitation) async =>
      invitation;

  @override
  Future<void> updateStatus({
    required String invitationId,
    required InvitationStatus status,
    String? respondedStatus,
    String? responderName,
    int? plusOnes,
  }) async {
    String? key;
    Invitation? old;
    for (final entry in _byCode.entries) {
      if (entry.value.id == invitationId) {
        key = entry.key;
        old = entry.value;
      }
    }
    if (key == null || old == null) return;
    final previous = old;
    _byCode[key] = Invitation(
      id: previous.id,
      weddingId: previous.weddingId,
      ownerId: previous.ownerId,
      code: previous.code,
      status: status,
      respondedStatus: respondedStatus ?? previous.respondedStatus,
      responderName: responderName ?? previous.responderName,
      plusOnes: plusOnes ?? previous.plusOnes,
    );
  }

  @override
  Future<void> addResponse(RsvpResponse response) async {
    // Document IDs are per invitation (one subcollection each), so
    // the same name on two codes is two documents.
    responsesByDocId[
        '${response.invitationId}/${rsvpResponseDocId(response.responderName)}'] = response;
  }

  @override
  Future<List<RsvpResponse>> getResponses(String invitationId) async =>
      responsesByDocId.values
          .where((r) => r.invitationId == invitationId)
          .toList();
}

/// Guest store that keys general rows by responder name, like the real
/// Firestore repository does with document IDs.
class _DocIdGuestRepository implements GuestRepository {
  final Map<String, Guest> rowsByDocId = {};
  var updateCalls = 0;

  List<Guest> get rows => rowsByDocId.values.toList();

  @override
  Future<List<Guest>> getGuests(String weddingId) async => rows;

  @override
  Future<Guest> addGuest(Guest guest) async {
    final saved = Guest.fromMap('manual-${rows.length}', guest.toMap());
    rowsByDocId[saved.id] = saved;
    return saved;
  }

  @override
  Future<Guest> upsertGeneralGuest(Guest guest) async {
    final docId = generalGuestDocId(guest.name);
    final saved = Guest.fromMap(docId, guest.toMap());
    rowsByDocId[docId] = saved;
    return saved;
  }

  @override
  Future<void> updateGuest(Guest guest) async {
    updateCalls++;
  }

  @override
  Future<void> deleteGuest({
    required String weddingId,
    required String guestId,
  }) async {}
}

Invitation _general(String id, String code) => Invitation(
      id: id,
      weddingId: 'w1',
      ownerId: 'owner1',
      code: code,
      status: InvitationStatus.sent,
    );

Future<ProviderContainer> _container(
  _DocIdInvitationRepository invitations,
  _DocIdGuestRepository guests,
) async {
  return ProviderContainer(
    overrides: [
      invitationRepositoryProvider.overrideWithValue(invitations),
      guestRepositoryProvider.overrideWithValue(guests),
      currentWeddingProvider.overrideWith((ref) async => null),
    ],
  );
}

void main() {
  test('names match after trimming, collapsing spaces and lowercasing',
      () {
    expect(normalizeResponderName('  Almaz   Bekele '), 'almaz bekele');
    expect(normalizeResponderName('ALMAZ'), 'almaz');
    expect(normalizeResponderName('ሳምራዊት'), 'ሳምራዊት');
  });

  test('slugs keep Amharic letters and give the same ID for one person',
      () {
    expect(responderSlug('ሳምራዊት ተስፋዬ'), 'ሳምራዊት-ተስፋዬ');
    expect(responderSlug('Almaz!'), 'almaz');
    expect(responderSlug('!!!'), 'unnamed');
    expect(
      rsvpResponseDocId('Almaz'),
      rsvpResponseDocId('  ALMAZ  '),
    );
    expect(
      generalGuestDocId('Almaz'),
      generalGuestDocId('almaz'),
    );
    expect(
      rsvpResponseDocId('Almaz'),
      isNot(rsvpResponseDocId('Bekele')),
    );
  });

  test('response map carries the normalized responder key', () {
    final response = const RsvpResponse(
      id: '',
      invitationId: 'inv1',
      weddingId: 'w1',
      responderName: '  Almaz ',
      status: GuestRsvpStatus.attending,
    );
    expect(response.toMap()['responderKey'], 'almaz');
    expect(
      response.toMap().keys.toSet(),
      {
        'invitationId',
        'weddingId',
        'responderName',
        'responderKey',
        'respondedStatus',
        'plusOnes',
        'createdAt',
      },
    );
  });

  test('same name answering twice updates one answer and one guest row',
      () async {
    final invitations = _DocIdInvitationRepository({
      'GENERAL1': _general('inv1', 'GENERAL1'),
    });
    final guests = _DocIdGuestRepository();
    final container = await _container(invitations, guests);
    addTearDown(container.dispose);
    final notifier = container.read(invitationControllerProvider.notifier);

    final first = await notifier.submitRsvp(
      code: 'GENERAL1',
      rsvpStatus: GuestRsvpStatus.attending,
      plusOnes: 1,
      responderName: 'Almaz',
    );
    expect(first, isTrue);
    expect(container.read(invitationControllerProvider).wasDuplicate,
        isFalse);

    final second = await notifier.submitRsvp(
      code: 'GENERAL1',
      rsvpStatus: GuestRsvpStatus.declined,
      plusOnes: 0,
      responderName: '  ALMAZ ',
    );
    expect(second, isTrue);
    expect(container.read(invitationControllerProvider).wasDuplicate,
        isTrue);

    expect(invitations.responsesByDocId, hasLength(1));
    expect(
      invitations.responsesByDocId.values.single.status,
      GuestRsvpStatus.declined,
    );
    expect(guests.rows, hasLength(1));
    expect(guests.rows.single.name, 'ALMAZ');
    expect(guests.rows.single.rsvpStatus, GuestRsvpStatus.declined);
    expect(guests.rows.single.plusOnes, 0);
  });

  test('different names still get their own answer and guest row',
      () async {
    final invitations = _DocIdInvitationRepository({
      'GENERAL1': _general('inv1', 'GENERAL1'),
    });
    final guests = _DocIdGuestRepository();
    final container = await _container(invitations, guests);
    addTearDown(container.dispose);
    final notifier = container.read(invitationControllerProvider.notifier);

    await notifier.submitRsvp(
      code: 'GENERAL1',
      rsvpStatus: GuestRsvpStatus.attending,
      responderName: 'Almaz',
    );
    await notifier.submitRsvp(
      code: 'GENERAL1',
      rsvpStatus: GuestRsvpStatus.maybe,
      responderName: 'Bekele',
    );

    expect(invitations.responsesByDocId, hasLength(2));
    expect(guests.rows, hasLength(2));
    expect(container.read(invitationControllerProvider).wasDuplicate,
        isFalse);
  });

  test('same name on two general codes shares one guest row', () async {
    final invitations = _DocIdInvitationRepository({
      'GENERAL1': _general('inv1', 'GENERAL1'),
      'GENERAL2': _general('inv2', 'GENERAL2'),
    });
    final guests = _DocIdGuestRepository();
    final container = await _container(invitations, guests);
    addTearDown(container.dispose);
    final notifier = container.read(invitationControllerProvider.notifier);

    await notifier.submitRsvp(
      code: 'GENERAL1',
      rsvpStatus: GuestRsvpStatus.attending,
      responderName: 'Almaz',
    );
    await notifier.submitRsvp(
      code: 'GENERAL2',
      rsvpStatus: GuestRsvpStatus.attending,
      responderName: 'Almaz',
    );

    // Two answers (one per invitation), but one guest row for the
    // wedding, so the Guests page counts the person once.
    expect(invitations.responsesByDocId, hasLength(2));
    expect(guests.rows, hasLength(1));
  });
}
