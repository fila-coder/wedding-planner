import 'guest_rsvp_status.dart';
import 'guest_side.dart';

class Guest {
  const Guest({
    required this.id,
    required this.weddingId,
    required this.name,
    required this.side,
    required this.rsvpStatus,
    this.phone,
    this.email,
    this.plusOnes = 0,
    this.notes,
    this.createdAt,
    this.updatedAt,
    // Lowercased, whitespace-collapsed name, set only on rows created
    // from a general-invitation answer. It lets the Firestore rules
    // check that a second answer updates the same person's row even if
    // they typed their name with different casing the second time.
    // Manually added guests have null here.
    this.responderKey,
  });

  final String id;
  final String weddingId;
  final String name;
  final GuestSide side;
  final GuestRsvpStatus rsvpStatus;
  final String? phone;
  final String? email;
  final int plusOnes;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? responderKey;

  Map<String, dynamic> toMap() => {
        'weddingId': weddingId,
        'name': name,
        'side': side.firestoreValue,
        'rsvpStatus': rsvpStatus.firestoreValue,
        'phone': phone,
        'email': email,
        'plusOnes': plusOnes,
        'notes': notes,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        // Only written for general-answer rows; omitting it for manual
        // guests keeps their documents exactly as before.
        if (responderKey != null) 'responderKey': responderKey,
      };

  factory Guest.fromMap(String id, Map<String, dynamic> map) {
    return Guest(
      id: id,
      weddingId: map['weddingId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      side: GuestSide.fromString(map['side'] as String?),
      rsvpStatus: GuestRsvpStatus.fromString(map['rsvpStatus'] as String?),
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      plusOnes: (map['plusOnes'] as num?)?.toInt() ?? 0,
      notes: map['notes'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
      responderKey: map['responderKey'] as String?,
    );
  }

  Guest copyWith({
    String? name,
    GuestSide? side,
    GuestRsvpStatus? rsvpStatus,
    String? phone,
    String? email,
    int? plusOnes,
    String? notes,
    DateTime? updatedAt,
    String? responderKey,
  }) {
    return Guest(
      id: id,
      weddingId: weddingId,
      name: name ?? this.name,
      side: side ?? this.side,
      rsvpStatus: rsvpStatus ?? this.rsvpStatus,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      plusOnes: plusOnes ?? this.plusOnes,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      responderKey: responderKey ?? this.responderKey,
    );
  }
}
