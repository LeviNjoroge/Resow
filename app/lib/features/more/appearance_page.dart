import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/appearance.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/palettes.g.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_icon.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_switch.dart';
import '../../core/widgets/rs_tap.dart';
import '../web_app/web_host.dart';

const colourNames = {
  ColourTheme.green: 'Green',
  ColourTheme.brown: 'Brown',
  ColourTheme.blue: 'Blue',
  ColourTheme.purple: 'Purple',
  ColourTheme.pink: 'Pink',
};

const _fontNames = {
  FontChoice.modern: 'Modern',
  FontChoice.rounded: 'Rounded',
  FontChoice.classic: 'Classic',
  FontChoice.easy: 'Easy to read',
};

/// Every choice applies at once and stays. There is nothing to save.
class AppearancePage extends ConsumerStatefulWidget {
  const AppearancePage({super.key});

  @override
  ConsumerState<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends ConsumerState<AppearancePage> {
  /// The fonts that can be shown as themselves.
  late final _ready = {FontChoice.modern, ref.read(appearanceProvider).font};
  FontChoice? _loading;
  FontChoice? _failed;

  @override
  void initState() {
    super.initState();
    // They are on the phone already. In a browser they would be a download that
    // nobody asked for.
    if (!ref.read(webHostProvider).isWeb) {
      for (final font in FontChoice.values) {
        unawaited(
          loadFont(font).then((_) {
            if (mounted) setState(() => _ready.add(font));
          }, onError: (_) {}),
        );
      }
    }
  }

  Future<void> _choose(FontChoice font) async {
    setState(() {
      _loading = font;
      _failed = null;
    });
    try {
      await ref.read(appearanceProvider.notifier).setFont(font);
      _ready.add(font);
    } on Object {
      // Another font chosen since then is what matters now.
      if (_loading == font) _failed = font;
    }
    if (mounted && _loading == font) setState(() => _loading = null);
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(appearanceProvider);
    final change = ref.read(appearanceProvider.notifier);
    return RsPage(
      tools: backTool(context, name: 'Back to More'),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const RsHead('Appearance'),
              const SizedBox(height: 24),
              RsSwitch(
                name: 'Mode',
                options: const ['System', 'Light', 'Dark'],
                chosen: appearance.mode.index,
                onChosen: (i) => change.setMode(AppearanceMode.values[i]),
              ),
              const SizedBox(height: Space.s32),
              ExcludeSemantics(child: RsText(colourNames[appearance.colour]!)),
              const SizedBox(height: Space.s12),
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: 'Colour',
                child: Wrap(
                  spacing: Space.s16,
                  runSpacing: Space.s16,
                  children: [
                    for (final colour in ColourTheme.values)
                      _Dot(
                        colour,
                        chosen: colour == appearance.colour,
                        onTap: () => change.setColour(colour),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              for (final font in FontChoice.values)
                _FontRow(
                  font,
                  chosen: font == appearance.font,
                  shown: _ready.contains(font) ? font : appearance.font,
                  onTap: () => _choose(font),
                ),
              Semantics(
                container: true,
                liveRegion: true,
                child: _failed == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: Space.s12),
                        child: RsText(
                          'The ${_fontNames[_failed]} font did not load, so '
                          'nothing has changed. Check your internet, then '
                          'choose it again.',
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.colour, {required this.chosen, required this.onTap});

  final ColourTheme colour;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final dark = look.palette.ground.computeLuminance() < 0.5;
    final pair = palettes[colour]!;
    return RsTap(
      onTap: onTap,
      label: colourNames[colour],
      selected: chosen,
      radius: 999,
      child: Container(
        width: Space.s48,
        height: Space.s48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: (dark ? pair.dark : pair.light).accent,
          shape: BoxShape.circle,
        ),
        // Only the chosen one is ticked, in the colours already in use.
        child: chosen ? const RsIcon(Glyph.check, tone: Tone.onAccent) : null,
      ),
    );
  }
}

/// The name of a font, written in it.
class _FontRow extends StatelessWidget {
  const _FontRow(
    this.font, {
    required this.shown,
    required this.chosen,
    required this.onTap,
  });

  final FontChoice font;
  final FontChoice shown;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    var style = resolveType(
      shown,
      TextRole.title,
      look.scaler,
    ).copyWith(color: look.palette.ink);
    if (!chosen) style = style.copyWith(fontWeight: FontWeight.w400);
    return RsTap(
      onTap: onTap,
      selected: chosen,
      minHeight: 52,
      minWidth: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _fontNames[font]!,
                style: style,
                textScaler: TextScaler.noScaling,
              ),
            ),
            if (chosen) const RsIcon(Glyph.check, tone: Tone.accent),
          ],
        ),
      ),
    );
  }
}
