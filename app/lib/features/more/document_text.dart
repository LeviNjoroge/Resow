import 'package:flutter/widgets.dart';

import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_inline_link.dart';

/// The few kinds of Markdown that the documents in legal/ use.
enum BlockKind { title, heading, paragraph, bullet, row }

@immutable
class TextBlock {
  const TextBlock(this.kind, this.text, {this.labels = const []});

  final BlockKind kind;

  /// Still with its `**`, `*` and links. The cells of a [BlockKind.row] are
  /// joined with new lines.
  final String text;

  /// The column names above a row.
  final List<String> labels;
}

List<TextBlock> readMarkdown(String source) {
  final blocks = <TextBlock>[];
  final words = <String>[];
  var labels = <String>[];
  void finish() {
    if (words.isEmpty) return;
    blocks.add(TextBlock(BlockKind.paragraph, words.join(' ')));
    words.clear();
  }

  for (final line in source.split('\n').map((line) => line.trim())) {
    if (line.startsWith('|')) {
      finish();
      final cells = [
        for (final cell in line.substring(1, line.length - 1).split('|'))
          cell.trim(),
      ];
      if (labels.isEmpty) {
        labels = cells;
      } else if (!cells.every((cell) => cell.startsWith('---'))) {
        blocks.add(TextBlock(BlockKind.row, cells.join('\n'), labels: labels));
      }
      continue;
    }
    labels = [];
    if (line.isEmpty) {
      finish();
    } else if (line.startsWith('# ')) {
      blocks.add(TextBlock(BlockKind.title, line.substring(2)));
    } else if (line.startsWith('## ')) {
      finish();
      blocks.add(TextBlock(BlockKind.heading, line.substring(3)));
    } else if (line.startsWith('- ')) {
      finish();
      blocks.add(TextBlock(BlockKind.bullet, line.substring(2)));
    } else {
      words.add(line);
    }
  }
  finish();
  return blocks;
}

class BlockView extends StatelessWidget {
  const BlockView(this.block, {super.key, required this.onLink});

  final TextBlock block;
  final ValueChanged<String> onLink;

  @override
  Widget build(BuildContext context) => switch (block.kind) {
    BlockKind.title => Padding(
      padding: const EdgeInsets.only(top: Space.s4),
      child: LargeTitle(block.text),
    ),
    BlockKind.heading => Padding(
      padding: const EdgeInsets.only(top: Space.s32),
      child: Semantics(
        header: true,
        headingLevel: 2,
        child: RsText(block.text, role: TextRole.title),
      ),
    ),
    BlockKind.paragraph => Padding(
      padding: const EdgeInsets.only(top: Space.s12),
      child: _Words(block.text, onLink: onLink),
    ),
    BlockKind.bullet => Padding(
      padding: const EdgeInsets.only(top: Space.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(child: RsText('•')),
          const SizedBox(width: Space.s12),
          Expanded(child: _Words(block.text, onLink: onLink)),
        ],
      ),
    ),
    // A table does not fit a phone, so each row becomes a short list.
    BlockKind.row => Padding(
      padding: const EdgeInsets.only(top: Space.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, cell) in block.text.split('\n').indexed) ...[
            if (i > 0) const SizedBox(height: Space.s4),
            _Words(
              i == 0 ? '**$cell**' : '${block.labels[i]}: $cell',
              onLink: onLink,
              role: i == 0 ? TextRole.body : TextRole.small,
            ),
          ],
        ],
      ),
    ),
  };
}

class _Words extends StatelessWidget {
  const _Words(this.text, {required this.onLink, this.role = TextRole.body});

  final String text;
  final ValueChanged<String> onLink;
  final TextRole role;

  static final _marks = RegExp(
    r'\*\*(.+?)\*\*|\*(.+?)\*|\[([^\]]+)\]\(([^)]+)\)',
  );

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: Look.of(context).style(role),
      children: _spans(Look.of(context), text),
    ),
    textScaler: TextScaler.noScaling,
  );

  List<InlineSpan> _spans(Look look, String text, [TextStyle? style]) {
    final spans = <InlineSpan>[];
    var from = 0;
    for (final mark in _marks.allMatches(text)) {
      if (mark.start > from) {
        final words = text.substring(from, mark.start);
        spans.add(
          TextSpan(
            text: spans.lastOrNull is WidgetSpan
                ? RsInlineLink.after(words)
                : words,
            style: style,
          ),
        );
      }
      from = mark.end;
      if (mark[1] case final strong?) {
        final weight = look.style(TextRole.chosen).fontWeight;
        spans.addAll(_spans(look, strong, TextStyle(fontWeight: weight)));
      } else if (mark[2] case final soft?) {
        spans.addAll(
          _spans(look, soft, TextStyle(color: look.palette.inkSoft)),
        );
      } else {
        spans.add(
          RsInlineLink.span(
            mark[3]!,
            role: role,
            onTap: () => onLink(mark[4]!),
          ),
        );
      }
    }
    if (from < text.length) {
      final rest = text.substring(from);
      spans.add(
        TextSpan(
          text: spans.lastOrNull is WidgetSpan
              ? RsInlineLink.after(rest)
              : rest,
          style: style,
        ),
      );
    }
    return spans;
  }
}
