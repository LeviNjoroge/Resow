import 'package:flutter/widgets.dart';

import '../../core/theme/look.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';

/// A few choices under one title. Answers with the place of the chosen one, or
/// null when closed without choosing.
Future<int?> showChoiceSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
  int? chosen,
}) => showRsSheet<int>(
  context,
  title: title,
  builder: (context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s32),
    child: Column(
      children: [
        for (final (i, option) in options.indexed)
          RsChoiceRow(
            label: option,
            chosen: i == chosen,
            onTap: () => Navigator.of(context).pop(i),
          ),
      ],
    ),
  ),
);
