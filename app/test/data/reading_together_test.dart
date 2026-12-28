import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/features/people/people_providers.dart';
import 'package:resow/features/records.dart';

void main() {
  late _Counter counter;
  late DriftRecords records;

  setUp(() {
    counter = _Counter();
    records = DriftRecords(
      ResowDatabase(NativeDatabase.memory().interceptWith(counter)),
      timeZone: () async => 'Africa/Nairobi',
    );
  });
  tearDown(() => records.close());

  test('after a save, all open screens read in one go', () async {
    final id = await records.savePerson(const PersonDetails(name: 'Amara'));
    final seen = <String?>[];
    final open = [
      records.watchPeople().listen((all) => seen.add(all.single.name)),
      records.watchPerson(id).listen((one) => seen.add(one!.summary.name)),
      records.watchPersonMore(id).listen((_) {}),
      records.watchToday().listen((_) {}),
    ];
    await pumpEventQueue();
    seen.clear();
    counter.clear();

    await records.updatePerson(id, const PersonDetails(name: 'Bo'));
    await pumpEventQueue();
    expect(seen, ['Bo', 'Bo']);
    expect(counter.outside, 0, reason: 'each opens and closes the file');
    expect(counter.transactions, 2, reason: 'one to save, one to read');
    for (final sub in open) {
      await sub.cancel();
    }
  });

  test('one query that fails leaves the others alone', () async {
    counter.refuse = 'toolbox_items';
    final id = await records.savePerson(const PersonDetails(name: 'Amara'));
    await Future.wait([
      expectLater(records.watchPersonMore(id), emitsError(anything)),
      expectLater(records.watchPeople(), emits(hasLength(1))),
      expectLater(records.watchPerson(id), emits(isNotNull)),
    ]);
  });

  test('a page that was open a moment ago has its words at once', () async {
    final id = await records.savePerson(const PersonDetails(name: 'Amara'));
    final container = ProviderContainer(
      overrides: [openRecordsProvider.overrideWithValue(() async => records)],
    );
    addTearDown(container.dispose);
    final person = personProvider(id);

    final first = container.listen(person, (_, _) {});
    expect(first.read().value, isNull);
    await container.read(person.future);
    first.close();
    await container.pump();

    // It changes while nobody looks.
    await records.updatePerson(id, const PersonDetails(name: 'Bo'));
    await pumpEventQueue();
    final again = container.listen(person, (_, _) {});
    expect(again.read().value, isNotNull);
    await pumpEventQueue();
    expect(again.read().value!.summary.name, 'Bo');

    // Nothing is left of someone who was deleted.
    again.close();
    await records.deletePerson(id);
    await pumpEventQueue();
    final gone = container.listen(person, (_, _) {});
    await pumpEventQueue();
    expect(gone.read(), isA<AsyncData<PersonWithVisits?>>());
    expect(gone.read().value, isNull);
  });
}

class _Counter extends QueryInterceptor {
  var transactions = 0;

  /// Queries that were not part of a transaction.
  var outside = 0;
  String? refuse;

  void clear() => transactions = outside = 0;

  @override
  TransactionExecutor beginTransaction(QueryExecutor parent) {
    transactions++;
    return super.beginTransaction(parent);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (refuse != null && statement.contains(refuse!)) {
      return Future.error(StateError('refused'));
    }
    if (executor is! TransactionExecutor) outside++;
    return executor.runSelect(statement, args);
  }
}
