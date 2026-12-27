/// What More and the backup reminder need to know.
class SafetyView {
  const SafetyView({required this.people, this.lastBackup, this.askedBackup});

  final int people;
  final DateTime? lastBackup;

  /// When Resow last suggested a backup.
  final DateTime? askedBackup;
}
