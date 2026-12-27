import 'package:flutter/widgets.dart';

import '../../core/theme/look.dart';
import 'person_words.dart';

/// The last twelve visits, oldest first: filled when they met, empty when
/// nobody was home, a leaf for a Bible study. Spoken in words.
class SeedRow extends StatelessWidget {
  const SeedRow(this.seeds, {super.key});

  final List<Seed> seeds;

  static const _most = 12;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    final shown = seeds.length > _most
        ? seeds.sublist(seeds.length - _most)
        : seeds;
    return Semantics(
      image: true,
      container: true,
      label: seedWords(seeds),
      child: Wrap(
        spacing: _gap,
        runSpacing: _gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final seed in shown)
            Container(
              width: seed == Seed.study ? 18 : 10,
              height: 10,
              decoration: BoxDecoration(
                color: seed == Seed.notHome ? null : palette.accent,
                border: Border.all(
                  color: seed == Seed.notHome
                      ? palette.control
                      : palette.accent,
                  width: 1.5,
                ),
                borderRadius: seed == Seed.study
                    ? const BorderRadius.only(
                        topRight: Radius.circular(9),
                        bottomLeft: Radius.circular(9),
                      )
                    : const BorderRadius.all(Radius.circular(5)),
              ),
            ),
        ],
      ),
    );
  }
}
