import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/plans.dart';
import '../../core/reminders/before_choices.dart';
import '../../core/reminders/reminder_ask.dart';
import '../../core/reminders/reminders.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../records_problem.dart';

class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(remindersStateProvider);
    final choices = ref.watch(reminderChoicesProvider).value;
    return RsPage(
      tools: (
        RsTool(
          Glyph.chevronLeft,
          name: 'Back to More',
          onTap: () => leave(context),
        ),
        null,
      ),
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s4),
              const LargeTitle('Reminders'),
              const SizedBox(height: Space.s20),
              if (state.hasError)
                const RecordsProblem()
              else
                ...switch (state.value) {
                  null => const [],
                  RemindersState.unavailable => const [
                    RsText(
                      kIsWeb
                          ? 'Reminders are not available in the web app yet. '
                                'Your planned visits are in Schedule.'
                          : 'Reminders are not available on this device. '
                                'Your planned visits are in Schedule.',
                    ),
                  ],
                  RemindersState.off => [const _Off()],
                  RemindersState.blocked => [const _Blocked()],
                  RemindersState.on => [if (choices != null) _On(choices)],
                },
            ],
          ),
        ),
      ],
    );
  }
}

class _Off extends ConsumerWidget {
  const _Off();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _State(
    children: [
      RsButton(
        'Turn on',
        onTap: () => unawaited(
          offerReminders(
            GoRouter.of(context),
            ProviderScope.containerOf(context, listen: false),
            again: true,
            place: ToastPlace.page,
          ),
        ),
      ),
    ],
  );
}

class _Blocked extends ConsumerWidget {
  const _Blocked();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(reminderDeviceProvider).openSettings;
    return _State(
      words: kIsWeb
          ? 'Your browser is blocking them. Allow notifications for Resow in '
                'its settings, then come back.'
          : 'Your phone is blocking them. Allow notifications for Resow in '
                'its settings, then come back.',
      children: [
        if (open != null)
          RsButton('Open settings', onTap: () => unawaited(open())),
      ],
    );
  }
}

class _State extends StatelessWidget {
  const _State({this.words, required this.children});

  final String? words;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const RsText('Reminders are off', role: TextRole.title),
      if (words case final words?) ...[
        const SizedBox(height: Space.s4),
        RsText(words),
      ],
      const SizedBox(height: Space.s20),
      ...children,
    ],
  );
}

class _On extends ConsumerWidget {
  const _On(this.choices);

  final ReminderChoices choices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final container = ProviderScope.containerOf(context, listen: false);
    Future<void> attempt(Future<void> Function() change) async {
      final toasts = ref.read(toastProvider.notifier);
      try {
        await change();
      } on Object {
        toasts.show(
          const Toast('This did not save. Try again.', place: ToastPlace.page),
        );
      }
    }

    Future<void> save({List<int>? before, int? nudgeAfter, bool? showNames}) =>
        attempt(() async {
          final records = await container.read(localRecordsProvider.future);
          await records.saveReminderChoice(
            before: before,
            nudgeAfter: nudgeAfter,
            showNames: showNames,
          );
        });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BeforeChoices(
          chosen: choices.before,
          onChanged: (before) => unawaited(save(before: before)),
        ),
        const SizedBox(height: Space.s20),
        RsSettingRow(
          label: 'Ask me to log a visit',
          value: '${lengthWords(choices.nudgeAfter)} after',
          onTap: () async {
            final minutes = await _choose(context, 'Ask me to log a visit', {
              for (final minutes in const [60, 120])
                minutes: '${lengthWords(minutes)} after',
            }, choices.nudgeAfter);
            if (minutes != null) await save(nudgeAfter: minutes);
          },
        ),
        RsSettingRow(
          label: 'Names in reminders',
          value: choices.showNames ? 'Shown' : 'Hidden',
          onTap: () async {
            final show = await _choose(context, 'Names in reminders', const {
              true: 'Shown',
              false: 'Hidden',
            }, choices.showNames);
            if (show != null) await save(showNames: show);
          },
        ),
        const SizedBox(height: Space.s12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RsWordButton(
            'Turn off',
            onTap: () => unawaited(attempt(() => turnOffReminders(container))),
          ),
        ),
      ],
    );
  }

  Future<T?> _choose<T>(
    BuildContext context,
    String title,
    Map<T, String> words,
    T chosen,
  ) => showRsSheet<T>(
    context,
    title: title,
    builder: (context) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
      children: [
        for (final MapEntry(key: value, value: label) in words.entries)
          RsChoiceRow(
            label: label,
            chosen: value == chosen,
            onTap: () => Navigator.of(context).pop(value),
          ),
      ],
    ),
  );
}
