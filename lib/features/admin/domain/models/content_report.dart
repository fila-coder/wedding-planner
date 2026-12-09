enum ReportStatus {
  open,
  reviewing,
  resolved,
  dismissed;

  String get firestoreValue {
    switch (this) {
      case ReportStatus.open:
        return 'open';
      case ReportStatus.reviewing:
        return 'reviewing';
      case ReportStatus.resolved:
        return 'resolved';
      case ReportStatus.dismissed:
        return 'dismissed';
    }
  }

  static ReportStatus fromString(String? v) {
    switch (v) {
      case 'reviewing':
        return ReportStatus.reviewing;
      case 'resolved':
        return ReportStatus.resolved;
      case 'dismissed':
        return ReportStatus.dismissed;
      case 'open':
      default:
        return ReportStatus.open;
    }
  }
}

enum ReportTargetType {
  vendor,
  user,
  other;

  String get firestoreValue {
    switch (this) {
      case ReportTargetType.vendor:
        return 'vendor';
      case ReportTargetType.user:
        return 'user';
      case ReportTargetType.other:
        return 'other';
    }
  }

  static ReportTargetType fromString(String? v) {
    switch (v) {
      case 'vendor':
        return ReportTargetType.vendor;
      case 'user':
        return ReportTargetType.user;
      default:
        return ReportTargetType.other;
    }
  }
}

class ContentReport {
  const ContentReport({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.reason,
    required this.status,
    this.targetName,
    this.details,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String reporterId;
  final ReportTargetType targetType;
  final String targetId;
  final String? targetName;
  final String reason;
  final String? details;
  final ReportStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toMap() => {
        'reporterId': reporterId,
        'targetType': targetType.firestoreValue,
        'targetId': targetId,
        'targetName': targetName,
        'reason': reason,
        'details': details,
        'status': status.firestoreValue,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory ContentReport.fromMap(String id, Map<String, dynamic> map) {
    return ContentReport(
      id: id,
      reporterId: map['reporterId'] as String? ?? '',
      targetType: ReportTargetType.fromString(map['targetType'] as String?),
      targetId: map['targetId'] as String? ?? '',
      targetName: map['targetName'] as String?,
      reason: map['reason'] as String? ?? '',
      details: map['details'] as String?,
      status: ReportStatus.fromString(map['status'] as String?),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String)
          : null,
    );
  }
}
