import '../models/invitation.dart';
import '../models/invitation_status.dart';
import '../models/rsvp_response.dart';

abstract class InvitationRepository {
  Future<List<Invitation>> getInvitations(String weddingId);

  Future<Invitation?> getByCode(String code);

  Future<Invitation> createInvitation(Invitation invitation);

  Future<void> updateStatus({
    required String invitationId,
    required InvitationStatus status,
    String? respondedStatus,
    String? responderName,
    int? plusOnes,
  });

  /// Save one answer to a general invitation. Each call creates a new
  /// document, so earlier answers are never overwritten.
  Future<void> addResponse(RsvpResponse response);

  /// All saved answers for one invitation, oldest first.
  Future<List<RsvpResponse>> getResponses(String invitationId);
}

