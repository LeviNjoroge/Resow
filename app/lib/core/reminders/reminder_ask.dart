import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/records.dart';
import '../data/drift_records.dart';
import '../theme/look.dart';
import '../widgets/rs_buttons.dart';
import '../widgets/rs_sheet.dart';
import '../widgets/rs_toast.dart';
import 'reminders.dart';

/// Explains reminders and offers to turn them on. By itself this happens once,
/// when the first visit is planned; [again] is for someone who asked.
///
/// Works after the screen that called it has closed, so call it with what
/// outlives that screen.
Future<void> offerReminders(
  GoRouter router,
  ProviderContainer container, {
  bool again = false,
  ToastPlace place = ToastPlace.tabs,
}) async {
  // Nothing may be listening, and a provider without a listener stands still.
  final listening = [
    container.listen(remindersStateProvider, (_, _) {}),
    container.listen(reminderChoicesProvider, (_, _) {}),
  ];
  try {
    final state = await container.read(remindersStateProvider.future);
    final choices = await container.read(reminderChoicesProvider.future);
    if (state != RemindersState.off || (choices.asked && !again)) return;
    // The screen that called this has to be gone, or it takes the sheet along.
    await WidgetsBinding.instance.endOfFrame;
    final context = router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final yes = await showRsSheet<bool>(
      context,
      title: 'Get a reminder',
      builder: (context) => const _Ask(),
    );
    if (yes == true) {
      await turnOnReminders(container);
    } else {
      final records = await container.read(localRecordsProvider.future);
      await records.saveReminderChoice(asked: true);
    }
  } on ReminderFailed {
    container
        .read(toastProvider.notifier)
        .show(
          Toast(
            'Reminders could not be turned on. Try again later.',
            place: place,
          ),
        );
  } on Object {
    // The visit is saved. Reminders can still be turned on under More.
  } finally {
    for (final one in listening) {
      one.close();
    }
  }
}

class _Ask extends StatelessWidget {
  const _Ask();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RsText(
          'Resow can remind you before a visit. Reminders may show a name, '
          'which you can hide in More.',
          tone: Tone.soft,
        ),
        const SizedBox(height: Space.s20),
        RsButton('Turn on', onTap: () => Navigator.of(context).pop(true)),
        const SizedBox(height: Space.s4),
        RsWordButton('Not now', onTap: () => Navigator.of(context).pop(false)),
      ],
    ),
  );
}
