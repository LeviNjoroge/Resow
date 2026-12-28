import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/safety.dart';
import '../../core/reminders/reminders.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/appearance.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../counting.dart';
import '../lock/app_lock.dart';
import '../map/offline/offline_maps.dart';
import '../map/offline/offline_maps_page.dart';
import '../records.dart';
import '../schedule/schedule_state.dart';
import '../web_app/web_host.dart';
import '../when.dart';
import 'appearance_page.dart';
import 'pioneer_page.dart';

final safetyProvider = StreamProvider<SafetyView>((ref) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchSafety();
});

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final safety = ref.watch(safetyProvider).value;
    final month = ref.watch(monthSummaryProvider((now.year, now.month))).value;
    final before = ref.watch(reminderChoicesProvider).value?.before;
    final rows = <(String, String, String)?>[
      (
        months[now.month - 1],
        month == null
            ? ''
            : '${count(month.visits, 'visit')}, '
                  '${count(month.studies, 'Bible study', 'Bible studies')}',
        Routes.summary,
      ),
      null,
      (
        'Back up',
        safety == null ? '' : lastBackup(safety.lastBackup, now),
        Routes.backup,
      ),
      ('App lock', ref.watch(appLockProvider).kind.words, Routes.lock),
      (
        'Reminders',
        switch (ref.watch(remindersStateProvider).value) {
          RemindersState.on =>
            before == null || before.isEmpty ? 'On' : beforeWords(before),
          RemindersState.off || RemindersState.blocked => 'Off',
          _ => '',
        },
        Routes.reminders,
      ),
      if (ref.watch(mapShelfProvider) != null)
        (
          'Offline maps',
          keptMapsWords(ref.watch(offlineMapsProvider)),
          Routes.offlineMaps,
        ),
      (
        'Pioneer mode',
        switch (ref.watch(pioneerProvider).value) {
          null => '',
          final pioneer => pioneerWord(pioneer.kind),
        },
        Routes.pioneer,
      ),
      (
        'Appearance',
        colourNames[ref.watch(appearanceProvider).colour]!,
        Routes.appearance,
      ),
      null,
      if (ref.watch(webHostProvider).isWeb)
        ('Paste a share link', '', Routes.pasteLink),
      ('Help', '', Routes.help),
      ('About', '', Routes.about),
    ];
    return RsPage(
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.only(top: 17, bottom: Space.s12),
          sliver: SliverToBoxAdapter(child: LargeTitle('More')),
        ),
        SliverList.list(
          children: [
            for (final row in rows)
              if (row case (final label, final value, final route))
                RsSettingRow(
                  label: label,
                  value: value,
                  onTap: () => context.push(route),
                )
              else
                const SizedBox(height: Space.s20),
          ],
        ),
      ],
    );
  }
}
