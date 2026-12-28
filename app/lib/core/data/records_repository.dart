import 'models.dart';

/// The only way screens reach a record. The encrypted database implements it in
/// the app, and an in-memory version implements it in tests and previews.
abstract interface class RecordsRepository {
  /// Emits at once, then again after any change that affects it.
  Stream<TodayView> watchToday();

  /// Null when the person does not exist.
  Future<LogContext?> logContext(String personId);

  Future<void> saveDraft(String personId, VisitDraft draft);

  /// Saves the visit in one transaction, and completes only once it is stored:
  ///
  /// * every open plan up to and including today becomes done
  /// * when they met, a later open plan is replaced by [NewVisit.next], or
  ///   cancelled if that is null; when not at home, later plans stay
  /// * what was left or shown is stored with it
  /// * when they met, the draft is cleared; when not at home, it is kept
  ///
  /// Returns the visit's id. Throws [SaveFailed] and changes nothing on failure.
  Future<String> logVisit(NewVisit visit);

  /// Removes a visit just saved, with what was left or shown, and restores the
  /// plans exactly as they were.
  Future<void> undoLogVisit(String visitId);

  Future<void> close();
}
