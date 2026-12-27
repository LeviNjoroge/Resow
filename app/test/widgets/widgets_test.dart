import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/theme/icons.g.dart';
import 'package:resow/core/widgets/rs_buttons.dart';
import 'package:resow/core/widgets/rs_rows.dart';
import 'package:resow/core/widgets/rs_switch.dart';
import 'package:resow/core/widgets/rs_tab_bar.dart';

import 'harness.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('keyboard: a 3 px accent ring 3 px outside, and Enter works', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester);
    final ring = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.foregroundPainter != null,
    );
    expect(ring, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(ring, findsOneWidget);
    expect(find.ancestor(of: find.text('Log visit'), matching: ring), findsOne);
    final size = tester.getSize(ring);
    expect(
      ring,
      paints
        ..rrect() // the button itself
        ..rrect(
          color: const Color(0xFF294C2A),
          strokeWidth: 3,
          style: PaintingStyle.stroke,
          rrect: RRect.fromRectAndRadius(
            (Offset.zero & size).inflate(4.5),
            Radius.circular(size.height / 2 + 4.5),
          ),
        ),
    );
    // Every stop shows exactly one ring.
    for (var i = 0; i < 7; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(ring, findsOneWidget, reason: 'stop $i');
    }
    await pumpApp(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('What you talked about'), findsOneWidget);
  });

  testWidgets('a button label stays on one line at any size', (tester) async {
    for (final scale in [1.0, 2.0, 3.0]) {
      await pumpPart(
        tester,
        SizedBox(
          width: 280,
          child: Center(child: RsButton('Turn on reminders', onTap: () {})),
        ),
        scale: scale,
      );
      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(find.text('Turn on reminders'));
      expect(text.maxLines, 1);
      expect(
        tester.getSize(find.byType(RsButton)).width,
        lessThanOrEqualTo(280),
      );
    }
  });

  testWidgets('a tool is 48 by 48 and says its name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPart(tester, RsTool(Glyph.x, name: 'Close', onTap: () {}));
    expect(tester.getSize(find.byType(RsTool)), const Size(48, 48));
    expect(find.semantics.byLabel('Close'), findsOne);
    handle.dispose();
  });

  testWidgets('the switch sits side by side, or stacks', (tester) async {
    Future<(Rect, Rect)> at(double width, double scale) async {
      await pumpPart(
        tester,
        SizedBox(
          width: width,
          child: RsSwitch(
            name: 'Did you meet?',
            options: const ['Met', 'Not at home'],
            chosen: 0,
            onChosen: (_) {},
          ),
        ),
        scale: scale,
      );
      return (
        tester.getRect(find.text('Met')),
        tester.getRect(find.text('Not at home')),
      );
    }

    final (met, not) = await at(350, 1);
    expect(met.center.dy, not.center.dy);
    final (metLarge, notLarge) = await at(280, 2);
    expect(notLarge.top, greaterThanOrEqualTo(metLarge.bottom));
  });

  testWidgets('a value drops below its label when it does not fit', (
    tester,
  ) async {
    Future<(Rect, Rect)> at(double scale) async {
      await pumpPart(
        tester,
        SizedBox(
          width: 350,
          child: RsSettingRow(
            label: 'Next visit',
            value: 'Saturday, 2:00\u00A0pm',
            onTap: () {},
          ),
        ),
        scale: scale,
      );
      return (
        tester.getRect(find.text('Next visit')),
        tester.getRect(find.textContaining('Saturday')),
      );
    }

    final (label, value) = await at(1);
    expect(label.center.dy, value.center.dy);
    expect(value.right - label.left, 350);
    final (labelLarge, valueLarge) = await at(2);
    expect(valueLarge.top, greaterThanOrEqualTo(labelLarge.bottom));
    expect(valueLarge.left, labelLarge.left);
  });

  testWidgets('wide windows keep one centred column', (tester) async {
    for (final width in [768.0, 1280.0]) {
      setScreen(tester, width: width);
      await pumpApp(tester);
      final left = (width - 560) / 2;
      expect(tester.getTopLeft(find.text('Mary Wanjiru')).dx, left + 20);
      expect(
        tester.getRect(find.byType(RsTabBar)),
        Rect.fromLTWH(left, 844 - 68, 560, 68),
      );
    }
  });

  testWidgets('no movement when the device asks for less', (tester) async {
    setScreen(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await pumpApp(tester);
    await tester.tap(find.text('Log visit'));
    // Two frames: one to open the page, one to read the person.
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('What you talked about'), findsOneWidget);
    expect(find.text('Log visit'), findsNothing);
  });
}
