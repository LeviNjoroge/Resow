import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../place_page.dart';
import '../../../core/theme/look.dart';
import '../../../core/widgets/rs_buttons.dart';
import '../../../core/widgets/rs_sheet.dart';
import '../../../core/widgets/rs_toast.dart';
import 'county.dart';
import 'offline_maps.dart';

enum _Answer { now, wifi, later, never }

/// Counties that were offered since the app opened. "Not now" holds that long.
final _offeredProvider = Provider((ref) => <String>{});

/// After someone was pinned: offers to keep the map of that county.
///
/// Works after the screen that called it has closed, so call it with what
/// outlives that screen.
Future<void> offerMap(
  GoRouter router,
  ProviderContainer container,
  Pin? pin,
) async {
  if (pin == null || container.read(mapShelfProvider) == null) return;
  try {
    final maps = container.read(offlineMapsProvider.notifier);
    if (!await maps.mayAsk()) return;
    final county = (await container.read(countiesProvider.future))
        .where((c) => c.holds(pin.latitude, pin.longitude))
        .firstOrNull;
    if (county == null ||
        container.read(offlineMapsProvider)[county.id] != null ||
        !container.read(_offeredProvider).add(county.id)) {
      return;
    }
    // The screen that called this has to be gone, or it takes the sheet along.
    await WidgetsBinding.instance.endOfFrame;
    final context = router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final answer = await showRsSheet<_Answer>(
      context,
      title: 'Keep the ${county.name} map?',
      builder: (context) => _Offer(county),
    );
    final toasts = container.read(toastProvider.notifier);
    switch (answer) {
      case _Answer.now:
        toasts.show(Toast('Downloading the ${county.name} map'));
        final came = await maps.download(county.id);
        toasts.show(
          Toast(
            came
                ? 'The ${county.name} map is on this phone'
                : 'The map did not download. Try again in More.',
          ),
        );
      case _Answer.wifi:
        await maps.waitForWifi(county.id);
        toasts.show(const Toast('It downloads when you are on Wi-Fi'));
      case _Answer.never:
        await maps.neverAsk();
        toasts.show(const Toast('You can still download maps in More'));
      case _Answer.later || null:
    }
  } on Object {
    // The person is saved. Maps can still be downloaded in More.
  }
}

class _Offer extends StatelessWidget {
  const _Offer(this.county);

  final County county;

  @override
  Widget build(BuildContext context) {
    void answer(_Answer answer) => Navigator.of(context).pop(answer);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RsText(
            'It then works without internet. The download is about '
            '${county.megabytes} MB.',
            tone: Tone.soft,
          ),
          const SizedBox(height: Space.s20),
          RsButton('Download', onTap: () => answer(_Answer.now)),
          const SizedBox(height: Space.s4),
          RsWordButton('Wait for Wi-Fi', onTap: () => answer(_Answer.wifi)),
          RsWordButton('Not now', onTap: () => answer(_Answer.later)),
          RsWordButton('Don’t ask again', onTap: () => answer(_Answer.never)),
        ],
      ),
    );
  }
}
