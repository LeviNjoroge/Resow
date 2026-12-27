import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/look.dart';
import '../theme/type.dart';

/// Words on a line, not in a box. Grows to show everything written.
class RsNoteField extends StatefulWidget {
  const RsNoteField({super.key, required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  State<RsNoteField> createState() => _RsNoteFieldState();
}

class _RsNoteFieldState extends State<RsNoteField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final field = MediaQuery.withNoTextScaling(
      // The style is already at the reader's size.
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        style: look.style(TextRole.body),
        decoration: null,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        // Keyboards must not learn from what people write about others.
        enableIMEPersonalizedLearning: false,
        scrollPadding: const EdgeInsets.all(Space.s32),
      ),
    );
    return MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
        excludeFromSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RsText(widget.label, role: TextRole.small, tone: Tone.soft),
            const SizedBox(height: Space.s4),
            ListenableBuilder(
              listenable: _focus,
              child: field,
              builder: (context, child) {
                final focused = _focus.hasFocus;
                final line = focused ? 3.0 : 1.5;
                return Container(
                  constraints: BoxConstraints(
                    minHeight: math.max(36, look.scaler.scale(36)),
                  ),
                  padding: EdgeInsets.only(top: 4, bottom: 13.5 - line),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: focused
                            ? look.palette.accent
                            : look.palette.control,
                        width: line,
                      ),
                    ),
                  ),
                  child: child,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
