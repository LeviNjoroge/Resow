import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../web_app/web_host.dart';

typedef _Topic = ({
  String title,
  List<String> steps,
  (String label, String route)? go,
});

List<_Topic> _topics({required bool web}) => [
  (
    title: 'Move to a new phone',
    steps: [
      'On the old phone, go to More, then Back up. Write the passphrase down.',
      'Save the file where the new phone can reach it.',
      'On the new phone, install Resow and tap Import a backup.',
      'Choose the file and type the passphrase.',
      'Check that every study is there before you clear the old phone.',
    ],
    go: ('Back up', Routes.backup),
  ),
  (
    title: 'Share a study with a friend',
    steps: [
      'Ask the person first.',
      'Open the study, tap the three dots, then Share.',
      'Send the link to one friend. It works once, for seven days. Anyone who '
          'has it can open it.',
      'If a friend is visiting for you for a while, choose Hand over instead. '
          'Their new visits can come back to you.',
      'On iPhone, your friend copies the link, then opens Resow and goes to '
          'More, then Paste a share link.',
    ],
    go: null,
  ),
  (
    title: 'Fix late reminders',
    steps: [
      if (web) ...[
        'A browser may show a reminder late, or not at all.',
        'Allow notifications for Resow in your browser and on your device.',
      ] else ...[
        'Some phones hold reminders back to save the battery.',
        'In your phone’s settings, open Apps, then Resow. Allow notifications.',
        'On the same screen, open Battery and let Resow run without limits.',
      ],
      'Today always shows who is due.',
    ],
    go: ('Reminders', Routes.reminders),
  ),
  (
    title: 'Forgotten PIN or passphrase',
    steps: [
      'We cannot reset either one. We never receive them.',
      if (web)
        'PIN: clear the data your browser keeps for Resow. This deletes your '
            'records here. Then import a backup.'
      else
        'PIN: remove Resow and install it again. This deletes the records on '
            'this phone. Then import a backup.',
      'Passphrase: nobody can open that file. If your records are still here, '
          'make a new backup.',
    ],
    go: ('Back up', Routes.backup),
  ),
];

class HelpPage extends ConsumerWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RsPage(
    tools: backTool(context, name: 'Back to More'),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RsHead('Help'),
            const SizedBox(height: Space.s20),
            for (final topic in _topics(web: ref.watch(webHostProvider).isWeb))
              RsSettingRow(
                label: topic.title,
                value: '',
                onTap: () => Navigator.of(context)
                    .push(risingRoute<void>(context, (_) => _TopicPage(topic))),
              ),
          ],
        ),
      ),
    ],
  );
}

class _TopicPage extends StatelessWidget {
  const _TopicPage(this.topic);

  final _Topic topic;

  @override
  Widget build(BuildContext context) => RsPage(
    tools: backTool(
      context,
      name: 'Back to Help',
      onTap: () => Navigator.of(context).pop(),
    ),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RsHead(topic.title),
            const SizedBox(height: Space.s8),
            for (final step in topic.steps)
              Padding(
                padding: const EdgeInsets.only(top: Space.s12),
                child: RsText(step),
              ),
            if (topic.go case (final label, final route)) ...[
              const SizedBox(height: Space.s20),
              RsWordButton(label, onTap: () => context.push(route)),
            ],
          ],
        ),
      ),
    ],
  );
}
