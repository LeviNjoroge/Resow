import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../welcome/first_run.dart';
import 'web_host.dart';

/// How to put the web app on the Home Screen, before anyone is added.
class InstallPage extends ConsumerWidget {
  const InstallPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = ref.watch(webHostProvider);
    return RsPage(slivers: [host.isIphone ? const _Iphone() : _Browser(host)]);
  }
}

class _Iphone extends StatelessWidget {
  const _Iphone();

  @override
  Widget build(BuildContext context) => const RsMoment(
    title: 'Add Resow to your Home Screen',
    line:
        'Do this first. Records saved in Safari do not move to the Home '
        'Screen app.',
    children: [
      SizedBox(height: 20),
      RsStep('Tap Share', 'At the bottom of Safari'),
      RsStep('Choose Add to Home Screen', 'You may need to scroll down'),
      RsStep('Open Resow from its new icon', 'Then add the first person'),
    ],
  );
}

/// One thing to do, and where. Not a button.
class RsStep extends StatelessWidget {
  const RsStep(this.what, this.where, {super.key});

  final String what;
  final String? where;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RsText(what),
          if (where case final where?) ...[
            const SizedBox(height: Space.s4),
            RsText(where, role: TextRole.small, tone: Tone.soft),
          ],
        ],
      ),
    ),
  );
}

class _Browser extends ConsumerWidget {
  const _Browser(this.host);

  final WebHost host;

  void _next(BuildContext context, WidgetRef ref) => context.go(
    ref.read(firstRunProvider).done ? Routes.today : Routes.welcome,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) => ValueListenableBuilder(
    valueListenable: host.canInstall,
    builder: (context, canInstall, _) => RsMoment(
      title: 'Install Resow',
      line: 'It gets its own icon and opens without internet.',
      children: [
        if (canInstall) ...[
          const SizedBox(height: Space.s32),
          RsButton(
            'Install',
            onTap: () async {
              if (await host.install() && context.mounted) _next(context, ref);
            },
          ),
          const SizedBox(height: Space.s8),
        ] else ...[
          // Some browsers have no way to ask, and some offer it a little later.
          const SizedBox(height: Space.s20),
          const RsText(
            'Open your browser’s menu and look for Install or Add to Home '
            'Screen.',
          ),
          const SizedBox(height: Space.s20),
        ],
        RsWordButton('Not now', onTap: () => _next(context, ref)),
      ],
    ),
  );
}
