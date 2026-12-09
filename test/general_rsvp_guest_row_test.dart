import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/core/utils/responder_name.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest_rsvp_status.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest_side.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/repositories/guest_repository.dart';
import 'package:wedding_planner_ethiopia/features/guests/presentation/providers/guest_provider.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation_status.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/rsvp_response.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/repositories/invitation_repository.dart';
import 'package:wedding_planner_ethiopia/features/invitations/presentation/providers/invitation_provider.dart';
import 'package:wedding_planner_ethiopia/features/wedding/presentation/providers/wedding_provider.dart';

/// In-memory invitation store for submitRsvp tests.
class _MemoryInvitationRepository implements InvitationRepository {
  _MemoryInvitationRepository(this._byCode);

  final Map<String, Invitation> _byCode;
  final responses = <RsvpResponse>[];
  var updateStatusCalls = 0;

  @override
  Future<List<Invitation>> getInvitations(String weddingId) async => const [];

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
    updateStatusCalls++;
  }

  @override
  Future<void> addResponse(RsvpResponse response) async {
    responses.add(response);
  }

  @override
  Future<List<RsvpResponse>> getResponses(String invitationId) async =>
      responses.where((r) => r.invitationId == invitationId).toList();
}

/// In-memory guest store that records every write submitRsvp makes.
class _MemoryGuestRepository implements GuestRepository {
  _MemoryGuestRepository({List<Guest> guests = const []})
      : _guests = List.of(guests);

  final List<Guest> _guests;
  final added = <Guest>[];
  final updated = <Guest>[];
  var failUpdates = false;

  @override
  Future<List<Guest>> getGuests(String weddingId) async =>
      List.unmodifiable(_guests);

  @override
  Future<Guest> addGuest(Guest guest) async {
    final saved = Guest.fromMap('g${added.length + 1}', guest.toMap());
    added.add(saved);
    _guests.add(saved);
    return saved;
  }

  @override
  Future<Guest> upsertGeneralGuest(Guest guest) async {
    // Mirrors the Firestore implementation: one document per responder
    // name, so a second answer replaces the row instead of adding one.
    final docId = generalGuestDocId(guest.name);
    final saved = Guest.fromMap(docId, guest.toMap());
    final i = _guests.indexWhere((g) => g.id == docId);
    if (i >= 0) {
      _guests[i] = saved;
    } else {
      added.add(saved);
      _guests.add(saved);
    }
    return saved;
  }

  @override
  Future<void> updateGuest(Guest guest) async {
    if (failUpdates) {
      throw Exception('permission-denied');
    }
    updated.add(guest);
    final i = _guests.indexWhere((g) => g.id == guest.id);
    if (i >= 0) _guests[i] = guest;
  }

  @override
  Future<void> deleteGuest({
    required String weddingId,
    required String guestId,
  }) async {}
}

Invitation _generalInvitation() => const Invitation(
      id: 'inv1',
      weddingId: 'w1',
      ownerId: 'owner1',
      code: 'GENERAL1',
      status: InvitationStatus.sent,
    );

void main() {
  test('general answer builds a guest row: name, status, side both',
      () {
    final guest = generalGuestForResponse(
      weddingId: 'w1',
      responderName: '  Almaz  ',
      status: GuestRsvpStatus.attending,
      plusOnes: 2,
    );
    expect(guest.name, 'Almaz');
    expect(guest.weddingId, 'w1');
    expect(guest.side, GuestSide.both);
    expect(guest.rsvpStatus, GuestRsvpStatus.attending);
    expect(guest.plusOnes, 2);
    expect(guest.phone, isNull);
    expect(guest.email, isNull);
    expect(guest.notes, generalGuestNote);
  });

  test('general guest row writes exactly the fields the rules allow', () {
    final guest = generalGuestForResponse(
      weddingId: 'w1',
      responderName: 'Almaz',
      status: GuestRsvpStatus.maybe,
    );
    expect(guest.responderKey, 'almaz');
    // FirestoreGuestRepository.upsertGeneralGuest writes toMap() plus
    // the two timestamps, with the same keys. If this set changes, the
    // public create rule in firebase/firestore.rules must change too.
    expect(
      guest.toMap().keys.toSet(),
      {
        'weddingId',
        'name',
        'side',
        'rsvpStatus',
        'phone',
        'email',
        'plusOnes',
        'notes',
        'createdAt',
        'updatedAt',
        'responderKey',
      },
    );
    expect(guest.toMap()['side'], 'both');
  });

  test('general submit saves the answer AND adds a guest row', () async {
    final invitations = _MemoryInvitationRepository({
      'GENERAL1': _generalInvitation(),
    });
    final guests = _MemoryGuestRepository();
    final container = ProviderContainer(
      overrides: [
        invitationRepositoryProvider.overrideWithValue(invitations),
        guestRepositoryProvider.overrideWithValue(guests),
        currentWeddingProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(invitationControllerProvider.notifier)
        .submitRsvp(
          code: 'GENERAL1',
          rsvpStatus: GuestRsvpStatus.attending,
          plusOnes: 1,
          responderName: 'Almaz',
        );

    expect(ok, isTrue);
    expect(invitations.responses, hasLength(1));
    expect(invitations.updateStatusCalls, 1);
    expect(guests.added, hasLength(1));
    expect(guests.added.single.name, 'Almaz');
    expect(guests.added.single.rsvpStatus, GuestRsvpStatus.attending);
    expect(guests.added.single.plusOnes, 1);
    expect(guests.updated, isEmpty);
  });

  test('individual submit updates the linked guest and adds no row',
      () async {
    final linked = Guest(
      id: 'g1',
      weddingId: 'w1',
      name: 'Bekele',
      side: GuestSide.groom,
      rsvpStatus: GuestRsvpStatus.pending,
    );
    final invitations = _MemoryInvitationRepository({
      'PERSONAL1': const Invitation(
        id: 'inv2',
        weddingId: 'w1',
        ownerId: 'owner1',
        code: 'PERSONAL1',
        status: InvitationStatus.sent,
        guestId: 'g1',
        guestName: 'Bekele',
      ),
    });
    final guests = _MemoryGuestRepository(guests: [linked]);
    final container = ProviderContainer(
      overrides: [
        invitationRepositoryProvider.overrideWithValue(invitations),
        guestRepositoryProvider.overrideWithValue(guests),
        currentWeddingProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(invitationControllerProvider.notifier)
        .submitRsvp(
          code: 'PERSONAL1',
          rsvpStatus: GuestRsvpStatus.declined,
          responderName: 'Bekele',
        );

    expect(ok, isTrue);
    expect(guests.updated, hasLength(1));
    expect(guests.updated.single.rsvpStatus, GuestRsvpStatus.declined);
    expect(guests.added, isEmpty);
    expect(invitations.responses, isEmpty);
  });

  test('a denied guest update does not lose the answer', () async {
    final linked = Guest(
      id: 'g1',
      weddingId: 'w1',
      name: 'Bekele',
      side: GuestSide.groom,
      rsvpStatus: GuestRsvpStatus.pending,
    );
    final invitations = _MemoryInvitationRepository({
      'PERSONAL1': const Invitation(
        id: 'inv2',
        weddingId: 'w1',
        ownerId: 'owner1',
        code: 'PERSONAL1',
        status: InvitationStatus.sent,
        guestId: 'g1',
        guestName: 'Bekele',
      ),
    });
    final guests = _MemoryGuestRepository(guests: [linked])
      ..failUpdates = true;
    final container = ProviderContainer(
      overrides: [
        invitationRepositoryProvider.overrideWithValue(invitations),
        guestRepositoryProvider.overrideWithValue(guests),
        currentWeddingProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(invitationControllerProvider.notifier)
        .submitRsvp(
          code: 'PERSONAL1',
          rsvpStatus: GuestRsvpStatus.attending,
          responderName: 'Bekele',
        );

    expect(ok, isTrue);
    expect(invitations.updateStatusCalls, 1);
  });
}
