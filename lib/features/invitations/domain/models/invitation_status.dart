enum InvitationStatus {
  draft,
  sent,
  opened,
  responded;

  String get firestoreValue {
    switch (this) {
      case InvitationStatus.draft:
        return 'draft';
      case InvitationStatus.sent:
        return 'sent';
      case InvitationStatus.opened:
        return 'opened';
      case InvitationStatus.responded:
        return 'responded';
    }
  }

  static InvitationStatus fromString(String? value) {
    switch (value) {
      case 'sent':
        return InvitationStatus.sent;
      case 'opened':
        return InvitationStatus.opened;
      case 'responded':
        return InvitationStatus.responded;
      case 'draft':
      default:
        return InvitationStatus.draft;
    }
  }
}
