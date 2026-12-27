import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_inline_link.dart';
import '../../core/widgets/rs_mark.dart';
import '../../core/widgets/rs_page.dart';
import '../sharing/arrivals.dart';
import '../web_app/web_host.dart';
import 'first_run.dart';

/// The one screen before the app. It asks for no permission and no account.
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = Look.of(context).style(TextRole.small);
    InlineSpan link(String words, String document) => RsInlineLink.span(
      words,
      role: TextRole.small,
      onTap: () => context.push(Routes.document(document)),
    );
    return RsPage(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s48),
              const Spacer(flex: 5),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: RsMark(size: 56),
              ),
              const SizedBox(height: 24),
              const LargeTitle('Remember the people you visit'),
              const SizedBox(height: Space.s8),
              RsText(
                ref.watch(webHostProvider).isWeb
                    ? 'Your records stay in this browser. Anyone who can use '
                          'it may be able to read them, so keep this device '
                          'locked.'
                    : 'Your records stay on this phone. No account needed.',
                tone: Tone.soft,
              ),
              const SizedBox(height: Space.s48),
              const Spacer(flex: 4),
              Text.rich(
                TextSpan(
                  style: style,
                  children: [
                    const TextSpan(text: 'By starting, you agree to the '),
                    link('terms', 'terms'),
                    const TextSpan(text: ' and have read the '),
                    link('privacy policy', 'privacy'),
                    TextSpan(text: RsInlineLink.after('.')),
                  ],
                ),
                textScaler: TextScaler.noScaling,
              ),
              const SizedBox(height: Space.s16),
              RsButton(
                'Start',
                wide: true,
                onTap: () {
                  ref.read(firstRunProvider).finish();
                  // A shared link may be what brought them here.
                  final waiting = ref.read(arrivalsProvider).waiting;
                  context.go(waiting ? Routes.openShared : Routes.today);
                },
              ),
              const SizedBox(height: Space.s4),
              Center(
                child: RsWordButton(
                  'Import a backup',
                  onTap: () => context.push(Routes.import),
                ),
              ),
            ],
          ),
        ),
      ],
      bottomEdge: Space.s32,
    );
  }
}
