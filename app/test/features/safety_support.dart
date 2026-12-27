import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/lock/lock_device.dart';
import 'package:resow/features/web_app/web_host.dart';

import '../widgets/harness.dart';

class FakeWeb implements WebHost {
  FakeWeb({
    this.isIphone = false,
    this.isInstalled = false,
    bool canInstall = false,
    this.link,
  }) : canInstall = ValueNotifier(canInstall);

  @override
  bool get isWeb => true;
  @override
  final bool isIphone;
  @override
  bool isInstalled;
  @override
  final ValueNotifier<bool> canInstall;
  @override
  final ValueNotifier<bool> updateReady = ValueNotifier(false);
  String? link;

  @override
  Future<bool> install() async => isInstalled = true;

  @override
  String? takeLink() {
    final taken = link;
    link = null;
    return taken;
  }
}

/// Quick to compute. The real one has tests of its own.
Future<Uint8List> quickHash(String pin, Uint8List salt) async =>
    Uint8List.fromList([...pin.codeUnits, ...salt]);

final quickPins = pinHasherProvider.overrideWithValue(quickHash);

Future<void> addPeople(DriftRecords records, int count) async {
  const names = [
    'Mary Wanjiru',
    'Peter Otieno',
    'Grace Njeri',
    'Ruth',
    'James',
  ];
  for (var i = 0; i < count; i++) {
    await records.addPerson(PersonDetails(name: names[i % names.length]));
  }
}

/// Shows the screen in the smallest size with the largest text, in all fonts.
Future<void> expectFits(
  WidgetTester tester,
  Future<void> Function(FontChoice font) show, {
  required String reason,
  double height = 640,
}) async {
  setScreen(tester, width: 320, height: height, scale: 2);
  for (final font in FontChoice.values) {
    await show(font);
    expectTextFits(tester, reason: '$reason, ${font.name}');
    await expectReachable(tester);
  }
}
