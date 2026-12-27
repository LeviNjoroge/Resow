import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import 'arrivals.dart';
import 'share_link.dart';

/// For iPhone, where a link opens in the browser instead of in Resow.
class PasteLinkPage extends ConsumerStatefulWidget {
  const PasteLinkPage({super.key});

  @override
  ConsumerState<PasteLinkPage> createState() => _PasteLinkPageState();
}

class _PasteLinkPageState extends ConsumerState<PasteLinkPage> {
  final _link = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _open() {
    try {
      ShareLink.parse(_link.text);
    } on BadShareLink {
      setState(
        () => _problem =
            'Part of this link is missing. Copy the whole link and try again.',
      );
      return;
    }
    ref.read(arrivalsProvider).put(_link.text);
    context.pushReplacement(Routes.openShared);
  }

  @override
  Widget build(BuildContext context) => RsPage(
    tools: backTool(context, name: 'Back to More'),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RsHead('Paste a share link'),
            const SizedBox(height: 24),
            RsNoteField(
              label: 'Link',
              controller: _link,
              keyboard: TextInputType.url,
              capitals: TextCapitalization.none,
              onDone: _open,
            ),
            if (_problem != null) ...[
              const SizedBox(height: Space.s12),
              RsAlert(_problem!),
            ],
            const SizedBox(height: 28),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RsButton('Open', onTap: _open),
            ),
          ],
        ),
      ),
    ],
  );
}
