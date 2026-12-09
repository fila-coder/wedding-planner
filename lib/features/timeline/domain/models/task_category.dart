/// Wedding planning task categories — extensible.
enum TaskCategory {
  venue,
  decorations,
  photography,
  clothing,
  makeup,
  invitations,
  guests,
  payments,
  catering,
  videography,
  transportation,
  cake,
  music,
  other;

  String get firestoreValue {
    switch (this) {
      case TaskCategory.venue:
        return 'venue';
      case TaskCategory.decorations:
        return 'decorations';
      case TaskCategory.photography:
        return 'photography';
      case TaskCategory.clothing:
        return 'clothing';
      case TaskCategory.makeup:
        return 'makeup';
      case TaskCategory.invitations:
        return 'invitations';
      case TaskCategory.guests:
        return 'guests';
      case TaskCategory.payments:
        return 'payments';
      case TaskCategory.catering:
        return 'catering';
      case TaskCategory.videography:
        return 'videography';
      case TaskCategory.transportation:
        return 'transportation';
      case TaskCategory.cake:
        return 'cake';
      case TaskCategory.music:
        return 'music';
      case TaskCategory.other:
        return 'other';
    }
  }

  static TaskCategory fromString(String? value) {
    switch (value) {
      case 'venue':
        return TaskCategory.venue;
      case 'decorations':
        return TaskCategory.decorations;
      case 'photography':
        return TaskCategory.photography;
      case 'clothing':
        return TaskCategory.clothing;
      case 'makeup':
        return TaskCategory.makeup;
      case 'invitations':
        return TaskCategory.invitations;
      case 'guests':
        return TaskCategory.guests;
      case 'payments':
        return TaskCategory.payments;
      case 'catering':
        return TaskCategory.catering;
      case 'videography':
        return TaskCategory.videography;
      case 'transportation':
        return TaskCategory.transportation;
      case 'cake':
        return TaskCategory.cake;
      case 'music':
        return TaskCategory.music;
      case 'other':
      default:
        return TaskCategory.other;
    }
  }

  static const List<TaskCategory> all = TaskCategory.values;
}
