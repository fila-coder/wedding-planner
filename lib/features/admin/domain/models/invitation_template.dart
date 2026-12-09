class InvitationTemplate {
  const InvitationTemplate({
    required this.id,
    required this.title,
    required this.bodyAm,
    required this.bodyEn,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String title;
  final String bodyAm;
  final String bodyEn;
  final bool isActive;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
        'title': title,
        'bodyAm': bodyAm,
        'bodyEn': bodyEn,
        'isActive': isActive,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory InvitationTemplate.fromMap(String id, Map<String, dynamic> map) {
    return InvitationTemplate(
      id: id,
      title: map['title'] as String? ?? '',
      bodyAm: map['bodyAm'] as String? ?? '',
      bodyEn: map['bodyEn'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? true,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
