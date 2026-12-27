/// What More and the gentle reminders need to know.
class SafetyView {
  const SafetyView({
    required this.people,
    required this.visits,
    required this.studies,
    this.lastBackup,
    this.askedBackup,
    this.askedLock = false,
  });

  final int people;

  /// This month: visits where they met, and people studying who were met.
  final int visits;
  final int studies;
  final DateTime? lastBackup;

  /// When Resow last suggested a backup.
  final DateTime? askedBackup;
  final bool askedLock;
}
