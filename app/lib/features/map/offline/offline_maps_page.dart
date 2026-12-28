import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/icons.g.dart';
import '../../../core/theme/look.dart';
import '../../../core/theme/type.dart';
import '../../../core/widgets/rs_ask.dart';
import '../../../core/widgets/rs_buttons.dart';
import '../../../core/widgets/rs_page.dart';
import '../../../core/widgets/rs_progress.dart';
import '../../../core/widgets/rs_rows.dart';
import '../../../core/widgets/rs_sheet.dart';
import '../../../core/widgets/rs_toast.dart';
import 'county.dart';
import 'offline_maps.dart';

/// What More says about the maps.
String keptMapsWords(Map<String, KeptMap> maps) {
  final coming = maps.values.where((m) => m.state == MapState.coming).length;
  final kept = maps.values.where((m) => m.state == MapState.kept).length;
  if (coming > 0) return 'Downloading';
  return switch (kept) {
    0 => 'None',
    1 => '1 county',
    _ => '$kept counties',
  };
}

String _size(int bytes) => '${(bytes / 1000000).ceil()} MB';

class OfflineMapsPage extends ConsumerWidget {
  const OfflineMapsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counties = ref.watch(countiesProvider).value ?? const [];
    final maps = ref.watch(offlineMapsProvider);
    final mine = [
      for (final county in counties)
        if (maps[county.id] case final map?) (county, map),
    ];
    final rest = [
      for (final county in counties)
        if (!maps.containsKey(county.id)) county,
    ];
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
              const LargeTitle('Offline maps'),
              const SizedBox(height: Space.s12),
              const RsText(
                'A county you download works without internet. Downloads go on '
                'while Resow is open.',
                tone: Tone.soft,
              ),
              if (mine.isNotEmpty) ...[
                const SizedBox(height: Space.s20),
                const _Heading('On this phone'),
                for (final (county, map) in mine) _Mine(county, map),
              ],
              const SizedBox(height: Space.s20),
              const _Heading('Counties'),
            ],
          ),
        ),
        SliverList.builder(
          itemCount: rest.length,
          itemBuilder: (context, i) {
            final county = rest[i];
            return RsSettingRow(
              key: ValueKey(county.id),
              label: county.name,
              value: '${county.megabytes} MB',
              onTap: () => unawaited(_get(context, ref, county)),
            );
          },
        ),
      ],
    );
  }

  Future<void> _get(BuildContext context, WidgetRef ref, County county) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final maps = container.read(offlineMapsProvider.notifier);
    final toasts = container.read(toastProvider.notifier);
    final now = await showRsSheet<bool>(
      context,
      title: '${county.name} map',
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RsText(
              'The download is about ${county.megabytes} MB.',
              tone: Tone.soft,
            ),
            const SizedBox(height: Space.s20),
            RsButton('Download', onTap: () => Navigator.of(context).pop(true)),
            const SizedBox(height: Space.s4),
            RsWordButton(
              'Wait for Wi-Fi',
              onTap: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
    if (now == null) return;
    try {
      if (!now) return await maps.waitForWifi(county.id);
      if (await maps.download(county.id)) return;
    } on Object {
      // Said below.
    }
    toasts.show(
      const Toast(
        'The map did not download. Try again.',
        place: ToastPlace.page,
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.words);

  final String words;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: RsText(words, role: TextRole.title));
}

class _Mine extends ConsumerWidget {
  const _Mine(this.county, this.map);

  final County county;
  final KeptMap map;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maps = ref.read(offlineMapsProvider.notifier);
    return switch (map.state) {
      MapState.coming => Padding(
        padding: const EdgeInsets.only(top: Space.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RsProgress('Downloading ${county.name}', done: map.done),
            RsWordButton(
              'Cancel',
              onTap: () => unawaited(maps.remove(county.id)),
            ),
          ],
        ),
      ),
      MapState.waiting => RsSettingRow(
        label: county.name,
        value: 'Waiting for Wi-Fi',
        onTap: () => unawaited(_waiting(context, maps)),
      ),
      _ => RsSettingRow(
        label: county.name,
        value: _size(map.bytes ?? 0),
        onTap: () => unawaited(_delete(context, maps)),
      ),
    };
  }

  Future<void> _waiting(BuildContext context, OfflineMaps maps) async {
    final now = await showRsSheet<bool>(
      context,
      title: '${county.name} map',
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
        children: [
          for (final (words, answer) in const [
            ('Download now', true),
            ('Don’t download', false),
          ])
            RsChoiceRow(
              label: words,
              chosen: false,
              onTap: () => Navigator.of(context).pop(answer),
            ),
        ],
      ),
    );
    if (now == true) await maps.download(county.id);
    if (now == false) await maps.remove(county.id);
  }

  Future<void> _delete(BuildContext context, OfflineMaps maps) async {
    final yes = await askFirst(
      context,
      title: 'Delete the ${county.name} map?',
      body: 'People and their locations stay. You can download it again.',
      yes: 'Delete map',
      danger: true,
    );
    if (yes) await maps.remove(county.id);
  }
}
