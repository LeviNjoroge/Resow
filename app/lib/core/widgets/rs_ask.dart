import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import 'rs_buttons.dart';
import 'rs_sheet.dart';

/// Asks before doing something. True only when [yes] was tapped: going back or
/// tapping outside counts as no.
Future<bool> askFirst(
  BuildContext context, {
  required String title,
  String? body,
  required String yes,

  /// Null when there is nothing to refuse.
  String? no = 'Cancel',

  /// For what cannot be undone. The answer is then a word in the warning
  /// colour, never a filled button.
  bool danger = false,
}) async =>
    await showRsSheet<bool>(
      context,
      title: title,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (body != null) RsText(body, tone: Tone.soft),
            SizedBox(height: danger ? Space.s12 : Space.s20),
            if (danger)
              RsWordButton(
                yes,
                tone: Tone.danger,
                onTap: () => Navigator.of(context).pop(true),
              )
            else
              RsButton(yes, onTap: () => Navigator.of(context).pop(true)),
            if (no != null) ...[
              const SizedBox(height: Space.s4),
              RsWordButton(no, onTap: () => Navigator.of(context).pop(false)),
            ],
          ],
        ),
      ),
    ) ??
    false;
