import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/models.dart';
import '../../core/data/people_repository.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_tap.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../when.dart';
import 'person_words.dart';

/// Back to where someone came from, or to Studies when this page was opened by
/// its address.
void backToPeople(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(Routes.people);

/// Why something was not stored, for a page with typed words on it.
String saveProblemWords(Object error) => switch (error) {
  SaveFailed(problem: SaveProblem.storageFull) =>
    'This did not save because the phone is full. Your words are still here. '
        'Free some space, then try again.',
  NameRequired() => 'Add a name, or anything that helps you remember.',
  _ => 'This did not save. Your words are still here. Try again.',
};

/// Runs a change that has no words to lose, and says so if it fails. True when
/// it was stored.
Future<bool> stored(
  ToastNotifier toasts,
  Future<void> Function() change, {
  ToastPlace place = ToastPlace.page,
}) async {
  try {
    await change();
    return true;
  } catch (error) {
    toasts.show(
      Toast(
        error is SaveFailed && error.problem == SaveProblem.storageFull
            ? 'This did not save because the phone is full.'
            : 'This did not save. Try again.',
        place: place,
      ),
    );
    return false;
  }
}

/// A line that says why Save did not work, above the button.
class ProblemWords extends StatelessWidget {
  const ProblemWords(this.words, {super.key});

  final String? words;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: words == null
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.only(bottom: Space.s16),
            child: RsText(words!),
          ),
  );
}

/// A few plain words and one thing to do.
class Message extends StatelessWidget {
  const Message(this.text, {super.key, this.title, this.action, this.onTap});

  final String? title;
  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 300),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Heading(title!),
          const SizedBox(height: Space.s8),
        ],
        RsText(text, tone: title == null ? Tone.ink : Tone.soft),
        if (action != null) ...[
          const SizedBox(height: Space.s20),
          RsButton(action!, onTap: onTap),
        ],
      ],
    ),
  );
}

/// Before the first study: one large button and nothing else to do.
class NobodyYet extends StatelessWidget {
  const NobodyYet({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Heading('No studies yet'),
      const SizedBox(height: Space.s8),
      const RsText('Add someone you visit.', tone: Tone.soft),
      const SizedBox(height: 24),
      RsAddButton('Add study', onTap: onAdd),
    ],
  );
}

/// The screen's one title below the name.
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    headingLevel: 2,
    child: RsText(text, role: TextRole.title),
  );
}

/// What a page shows while its records are read, when they cannot be, and when
/// what it is about has gone.
class Waiting extends ConsumerWidget {
  const Waiting({
    super.key,
    required this.state,
    this.gone = 'This study is no longer in your records.',
    this.close = false,
  });

  final AsyncValue<Object?> state;
  final String gone;

  /// A cross instead of an arrow, as on the page that will come.
  final bool close;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = ref.watch(recordsProblemProvider);
    return RsPage(
      tools: (
        RsTool(
          close ? Glyph.x : Glyph.chevronLeft,
          name: close ? 'Close' : 'Back',
          onTap: () => backToPeople(context),
        ),
        null,
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: Space.s4),
          sliver: SliverToBoxAdapter(
            child: state.hasError
                ? Message(
                    problem.words,
                    action: problem.retry ? 'Try again' : null,
                    onTap: () => ref.invalidate(recordsProvider),
                  )
                : state.hasValue
                ? Message(
                    gone,
                    action: 'Go to Studies',
                    onTap: () => context.go(Routes.people),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

/// What was typed on a page that closed without being saved or thrown away. A
/// browser's Back button does that without asking. Kept in memory only, until
/// the page is opened again.
final unsavedProvider = Provider((ref) => Unsaved());

class Unsaved {
  final _kept = <String, Object>{};

  void keep(String page, Object typed) => _kept[page] = typed;

  T? take<T extends Object>(String page) => switch (_kept.remove(page)) {
    final T typed => typed,
    _ => null,
  };
}

/// Asks before typed words are thrown away. [changed] is asked at that moment.
class KeepWords extends StatelessWidget {
  const KeepWords({
    super.key,
    required this.changed,
    required this.onLeave,
    required this.child,
  });

  final bool Function() changed;

  /// Called when the words may go.
  final VoidCallback onLeave;
  final Widget child;

  static Future<void> leave(
    BuildContext context,
    bool Function() changed,
    VoidCallback onLeave,
  ) async {
    if (changed()) {
      final sure = await askFirst(
        context,
        title: 'Leave without saving?',
        body: 'What you changed here will be lost.',
        yes: 'Leave',
        no: 'Keep editing',
        danger: true,
      );
      if (!sure || !context.mounted) return;
    }
    onLeave();
    backToPeople(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) leave(context, changed, onLeave);
    },
    child: child,
  );
}

/// A day, then what was talked about.
class VisitRow extends StatelessWidget {
  const VisitRow({
    super.key,
    required this.visit,
    required this.when,
    this.voiceSeconds,
    required this.onTap,
  });

  final PastVisit visit;
  final When when;

  /// The length of its recording, said only when there are no words.
  final int? voiceSeconds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final words =
        visit.discussed ??
        (voiceSeconds == null ? null : 'Voice note, ${length(voiceSeconds!)}');
    return RsTap(
      onTap: onTap,
      minWidth: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RsText(when.visit(visit), role: TextRole.small, tone: Tone.soft),
            if (words != null) ...[
              const SizedBox(height: Space.s4),
              RsText(words),
            ],
          ],
        ),
      ),
    );
  }
}
