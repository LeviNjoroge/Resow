// A web entry point for looking at screens on sample data. Never shipped.
//
//   flutter build web -t dev/preview.dart
//   ?screen=today|log&state=due|empty|clear|loading|failed|filled|full|broken
//   &colour=green|brown|blue|purple|pink&mode=light|dark|system
//   &font=modern|rounded|classic|easy&scale=2&clock=24
//
// The clock stands still at Sunday 27 December 2026, 1:00 pm.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resow/app.dart';
import 'package:resow/core/data/memory_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/records_repository.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/core/theme/palette.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/records.dart';

DateTime _now() => DateTime(2026, 12, 27, 13);

MemoryRecords _sample(String state) {
  switch (state) {
    case 'empty':
      return MemoryRecords(now: _now);
    case 'clear':
      return MemoryRecords(now: _now)..add(
        id: 'peter',
        name: 'Peter Otieno',
        plan: const LocalSlot(2026, 12, 22, 17, 0),
      );
  }
  final records = MemoryRecords.sample(now: _now);
  if (state != 'due') {
    records.add(
      id: 'mary',
      name: 'Mary Wanjiru',
      plan: const LocalSlot(2026, 12, 27, 14, 0),
      nextTopic: 'Pick up at why we can trust the Bible.',
      bestWeekday: DateTime.saturday,
      draft: const VisitDraft(
        discussed: 'Read Psalm 37 together. She asked about her mother.',
      ),
    );
  }
  records.failWith = switch (state) {
    'full' => SaveProblem.storageFull,
    'broken' => SaveProblem.unknown,
    _ => null,
  };
  return records;
}

T _pick<T extends Enum>(List<T> values, String? name) =>
    values.asNameMap()[name] ?? values.first;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ask = Uri.base.queryParameters;
  final state = ask['state'] ?? 'due';
  var failed = false;
  Future<RecordsRepository> open() async {
    if (state == 'loading') await Completer<void>().future;
    if (state == 'failed' && !failed) {
      failed = true;
      throw StateError('Preview of records that do not open');
    }
    return _sample(state);
  }

  await loadFont(_pick(FontChoice.values, ask['font']));
  final scale = double.tryParse(ask['scale'] ?? '') ?? 1;
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        clockProvider.overrideWithValue(_now),
        openRecordsProvider.overrideWithValue(open),
        appearanceStoreProvider.overrideWithValue(
          MemoryAppearanceStore(
            Appearance(
              mode: _pick(AppearanceMode.values, ask['mode']),
              colour: _pick(ColourTheme.values, ask['colour']),
              font: _pick(FontChoice.values, ask['font']),
            ),
          ),
        ),
      ],
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: scale == 1 ? null : TextScaler.linear(scale),
            alwaysUse24HourFormat: ask['clock'] == '24',
          ),
          child: ResowApp(
            initialLocation: ask['screen'] == 'log'
                ? Routes.logVisit('mary')
                : Routes.today,
          ),
        ),
      ),
    ),
  );
}
