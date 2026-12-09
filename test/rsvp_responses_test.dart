import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest_rsvp_status.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation_status.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/rsvp_response.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/repositories/invitation_repository.dart';

/// In-memory stand-in for the Firestore responses subcollection: each
/// addResponse appends, it never overwrites an earlier answer.
class _MemoryInvitationRepository implements InvitationRepository {
  final _responses = <String, List<RsvpResponse>>{};

  @override
  Future<List<Invitation>> getInvitations(String weddingId) async => const [];

  @override
  Future<Invitation?> getByCode(String code) async => null;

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
  }) async {}

  @override
  Future<void> addResponse(RsvpResponse response) async {
    _responses.putIfAbsent(response.invitationId, () => []).add(response);
  }

  @override
  Future<List<RsvpResponse>> getResponses(String invitationId) async =>
      List.unmodifiable(_responses[invitationId] ?? const []);
}

void main() {
  test('RsvpResponse round-trips through toMap/fromMap', () {
    final response = RsvpResponse(
      id: 'r1',
      invitationId: 'inv1',
      weddingId: 'w1',
      responderName: 'Almaz',
      status: GuestRsvpStatus.attending,
      plusOnes: 2,
      createdAt: DateTime.utc(2026, 12, 4, 18, 44),
    );
    final restored = RsvpResponse.fromMap('r1', response.toMap());
    expect(restored.invitationId, 'inv1');
    expect(restored.responderName, 'Almaz');
    expect(restored.status, GuestRsvpStatus.attending);
    expect(restored.plusOnes, 2);
    expect(restored.createdAt, DateTime.utc(2026, 12, 4, 18, 44));
  });

  test('three general answers are all kept, none overwrites another', () async {
    final repo = _MemoryInvitationRepository();
    for (final (name, status) in [
      ('Almaz', GuestRsvpStatus.attending),
      ('Bekele', GuestRsvpStatus.declined),
      ('Chaltu', GuestRsvpStatus.maybe),
    ]) {
      await repo.addResponse(
        RsvpResponse(
          id: '',
          invitationId: 'inv1',
          weddingId: 'w1',
          responderName: name,
          status: status,
        ),
      );
    }
    final saved = await repo.getResponses('inv1');
    expect(saved.map((r) => r.responderName).toList(),
        ['Almaz', 'Bekele', 'Chaltu']);
    expect(saved.map((r) => r.status).toList(), [
      GuestRsvpStatus.attending,
      GuestRsvpStatus.declined,
      GuestRsvpStatus.maybe,
    ]);
  });
}
