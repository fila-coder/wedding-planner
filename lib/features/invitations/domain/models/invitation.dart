import 'invitation_status.dart';

/// Digital invitation with a shareable RSVP code.
class Invitation {
  const Invitation({
    required this.id,
    required this.weddingId,
    required this.ownerId,
    required this.code,
    required this.status,
    this.guestId,
    this.guestName,
    this.message,
    this.photoUrl,
    this.respondedStatus,
    this.responderName,
    this.plusOnes,
    this.createdAt,
    this.updatedAt,
    // Public wedding snapshot, copied at creation time so a guest opening
    // the RSVP page without signing in can still see the couple, date and
    // city. Weddings themselves are not publicly readable in Firestore
    // rules, so without this snapshot a guest would see only the code.
    // These fields are the invitation-card details already meant for
    // this guest. Old invitations created before this change have nulls.
    this.brideName,
    this.groomName,
    this.weddingDate,
    this.city,
    this.venueName,
  });

  final String id;
  final String weddingId;
  final String ownerId;
  /// Short code guests use to RSVP (e.g. on /rsvp/:code).
  final String code;
  final InvitationStatus status;
  final String? guestId;
  final String? guestName;
  final String? message;
  /// Optional couple photo on the invitation card.
  final String? photoUrl;
  /// Last RSVP choice submitted via this invitation (firestore value).
  final String? respondedStatus;
  final String? responderName;
  final int? plusOnes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? brideName;
  final String? groomName;
  final DateTime? weddingDate;
  final String? city;
  final String? venueName;

  Map<String, dynamic> toMap() => {
        'weddingId': weddingId,
        'ownerId': ownerId,
        'code': code,
        'status': status.firestoreValue,
        'guestId': guestId,
        'guestName': guestName,
        'message': message,
        'photoUrl': photoUrl,
        'respondedStatus': respondedStatus,
        'responderName': responderName,
        'plusOnes': plusOnes,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'brideName': brideName,
        'groomName': groomName,
        'weddingDate': weddingDate?.toIso8601String(),
        'city': city,
        'venueName': venueName,
      };

  factory Invitation.fromMap(String id, Map<String, dynamic> map) {
    return Invitation(
      id: id,
      weddingId: map['weddingId'] as String? ?? '',
      ownerId: map['ownerId'] as String? ?? '',
      code: map['code'] as String? ?? '',
      status: InvitationStatus.fromString(map['status'] as String?),
      guestId: map['guestId'] as String?,
      guestName: map['guestName'] as String?,
      message: map['message'] as String?,
      photoUrl: map['photoUrl'] as String?,
      respondedStatus: map['respondedStatus'] as String?,
      responderName: map['responderName'] as String?,
      plusOnes: (map['plusOnes'] as num?)?.toInt(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
      brideName: map['brideName'] as String?,
      groomName: map['groomName'] as String?,
      weddingDate: map['weddingDate'] != null
          ? DateTime.tryParse(map['weddingDate'] as String)
          : null,
      city: map['city'] as String?,
      venueName: map['venueName'] as String?,
    );
  }
}
