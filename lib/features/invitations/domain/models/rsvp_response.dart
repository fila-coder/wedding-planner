import 'package:wedding_planner_ethiopia/core/utils/responder_name.dart';
import 'package:wedding_planner_ethiopia/features/guests/domain/models/guest_rsvp_status.dart';

/// One answer to a general (አጠቃላይ) invitation.
///
/// A general invitation is shared with many people through one link/code,
/// so its answers must not overwrite each other on the parent invitation
/// document. Each answer is stored as its own document in
/// `invitations/{invitationId}/responses`, keyed by responder name (see
/// [rsvpResponseDocId]): a second answer under the same name overwrites
/// that name's document instead of adding a duplicate row. The parent
/// invitation only keeps the latest answer as a summary. Individual
/// invitations (one registered guest) do not use this: the same guest
/// changing their mind overwrites their single answer on the invitation
/// document.
class RsvpResponse {
  const RsvpResponse({
    required this.id,
    required this.invitationId,
    required this.weddingId,
    required this.responderName,
    required this.status,
    this.plusOnes = 0,
    this.createdAt,
  });

  final String id;
  final String invitationId;
  final String weddingId;
  final String responderName;
  final GuestRsvpStatus status;
  final int plusOnes;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
        'invitationId': invitationId,
        'weddingId': weddingId,
        'responderName': responderName,
        // Lowercased, whitespace-collapsed name. The Firestore rules use
        // this (not the display name) to check that a second write to the
        // same document really comes from the same person, whatever
        // casing they typed the second time.
        'responderKey': normalizeResponderName(responderName),
        'respondedStatus': status.firestoreValue,
        'plusOnes': plusOnes,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory RsvpResponse.fromMap(String id, Map<String, dynamic> map) {
    return RsvpResponse(
      id: id,
      invitationId: map['invitationId'] as String? ?? '',
      weddingId: map['weddingId'] as String? ?? '',
      responderName: map['responderName'] as String? ?? '',
      status: GuestRsvpStatus.fromString(map['respondedStatus'] as String?),
      plusOnes: (map['plusOnes'] as num?)?.toInt() ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
