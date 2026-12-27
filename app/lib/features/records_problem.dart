import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/look.dart';
import '../core/widgets/rs_buttons.dart';
import 'records.dart';

/// Shown in place of anything that could not be read.
class RecordsProblem extends ConsumerWidget {
  const RecordsProblem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = ref.watch(recordsProblemProvider);
    return Padding(
      padding: const EdgeInsets.only(top: Space.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RsText(problem.words),
          if (problem.retry) ...[
            const SizedBox(height: Space.s20),
            RsButton('Try again', onTap: () => ref.invalidate(recordsProvider)),
          ],
        ],
      ),
    );
  }
}
