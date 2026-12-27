// Invented people around Nairobi, in every state the screens can show. Used by
// dev/trial.dart. Never shipped.
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/tables.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/data/person_records.dart';

typedef _Pin = ({double latitude, double longitude});

/// Fills [records], which must be empty. [setClock] moves their clock, so that
/// visits can lie in the past. It is left at [now].
Future<void> addSamplePeople(
  DriftRecords records,
  ResowDatabase db, {
  required DateTime now,
  required void Function(DateTime) setClock,
}) => _Sample(records, db, now, setClock).fill();

class _Sample {
  _Sample(this.records, this.db, this.now, this.setClock);

  final DriftRecords records;
  final ResowDatabase db;
  final DateTime now;
  final void Function(DateTime) setClock;

  DateTime _day(int days, int hour, [int minute = 0]) =>
      DateTime(now.year, now.month, now.day + days, hour, minute);

  LocalSlot _slot(int days, int hour, [int minute = 0]) =>
      LocalSlot.of(_day(days, hour, minute));

  Future<String> _person(
    String name, {
    required String emoji,
    String? place,
    String? phone,
    _Pin? pin,
    Gender? gender,
    int firstMet = -40,
    Stage stage = Stage.returnVisit,
  }) {
    setClock(_day(firstMet, 9));
    return records.savePerson(
      PersonDetails(
        name: name,
        avatar: (kind: AvatarKind.emoji, value: emoji),
        address: place,
        phone: phone,
        pin: pin,
        gender: gender,
        firstVisitOn: _day(firstMet, 9),
      ),
      stage: stage,
    );
  }

  Future<String> _met(
    String id,
    int days, {
    int hour = 14,
    String said = '',
    String next = '',
    LocalSlot? plan,
  }) {
    setClock(_day(days, hour));
    return records.logVisit(
      NewVisit(
        personId: id,
        outcome: VisitOutcome.met,
        discussed: said,
        nextTopic: next,
        next: plan,
      ),
    );
  }

  Future<void> _missed(String id, int days, {int hour = 14}) {
    setClock(_day(days, hour));
    return records.logVisit(
      NewVisit(personId: id, outcome: VisitOutcome.notHome),
    );
  }

  Future<void> _cover(String id, CoverRole role, String friend) => db
      .into(db.covers)
      .insert(
        CoversCompanion.insert(
          id: _uuid(),
          personId: id,
          role: role,
          friendName: Value(friend),
          state: CoverState.active,
          createdAt: _day(-3, 10),
          updatedAt: _day(-3, 10),
        ),
      );

  Future<void> fill() async {
    await _mary();
    await _joseph();
    await _others();
    await _friends();
    await _stopped();
    setClock(now);
  }

  Future<void> _mary() async {
    final id = await _person(
      'Mary Wanjiru',
      emoji: '👩🏾',
      place: 'Green gate after the pharmacy, Ngong Road',
      phone: '+254 700 000 001',
      pin: (latitude: -1.3003, longitude: 36.7820),
      gender: Gender.female,
      firstMet: -36,
    );
    await _met(id, -36, said: 'She was carrying water, so it was short.');
    await _met(id, -29, said: 'Asked why there is so much suffering.');
    await _missed(id, -21);
    final visit = await _met(
      id,
      -8,
      said: 'Read Psalm 37 together. She asked about her mother.',
      next: 'Pick up at why we can trust the Bible.',
      plan: _slot(0, 14),
    );
    await records.addItem(visit, 'Why can we hope?');
    final item = (await records.watchItems(visit).first).single;
    await records.changeItem(
      item.id,
      title: item.title,
      covered: 'Up to the second question',
    );
  }

  /// A return visit that became a Bible study.
  Future<void> _joseph() async {
    const details = PersonDetails(
      name: 'Joseph Kamau',
      avatar: (kind: AvatarKind.emoji, value: '👨🏾'),
      address: 'Flat 4, blue flats, Kilimani',
      phone: '+254 700 000 002',
      pin: (latitude: -1.2905, longitude: 36.7868),
    );
    setClock(_day(-60, 9));
    final id = await records.savePerson(details);
    await _met(id, -60, hour: 18, said: 'Has questions about family life.');
    await _met(id, -52, hour: 18, said: 'Showed him how a study works.');
    setClock(_day(-46, 9));
    await records.savePerson(details, id: id, stage: Stage.study);
    await _met(id, -46, hour: 18, said: 'Lesson 1. He read well.');
    await _met(id, -39, hour: 18, said: 'Lesson 2.');
    await _missed(id, -32, hour: 18);
    await records.keepRecording(id, _hum(), seconds: 3, ending: 'wav');
    await _met(id, -11, hour: 18, plan: _slot(3, 18));
    await records.saveStudy(
      id,
      const Study(
        publication: 'Bible course',
        lesson: '8, from question 3',
        progress: 'Comes prepared. Reads the verses himself.',
      ),
    );
  }

  Future<void> _others() async {
    final grace = await _person(
      'Grace Achieng',
      emoji: '🌻',
      place: 'Kiosk opposite the school, Kawangware',
      pin: (latitude: -1.2840, longitude: 36.7460),
      firstMet: -20,
    );
    await _met(
      grace,
      -6,
      hour: 16,
      said: 'Nervous about a job interview.',
      next: 'Ask how the interview went.',
      plan: _slot(0, 16, 30),
    );

    final peter = await _person(
      'Peter Otieno',
      emoji: '👴🏾',
      place: 'House 12, Jamhuri estate',
      phone: '+254 700 000 003',
      pin: (latitude: -1.3035, longitude: 36.7660),
      firstMet: -50,
    );
    // One more miss, and Resow suggests another time.
    await _met(
      peter,
      -28,
      said: 'Short talk at the gate.',
      plan: _slot(-5, 17),
    );
    await _missed(peter, -14);
    await _missed(peter, -7);

    final njeri = await _person(
      'Mama Njeri',
      emoji: '🥭',
      place: 'Fruit stall by the bus stage, Adams Arcade',
      pin: (latitude: -1.3008, longitude: 36.7757),
      firstMet: -12,
    );
    await _met(
      njeri,
      -12,
      hour: 10,
      said: 'Friendly, but busy with customers.',
    );

    final brian = await _person(
      'Brian Mwangi',
      emoji: '☕',
      place: 'Coffee cart, Yaya Centre',
      firstMet: -9,
    );
    await _met(brian, -9, hour: 10, plan: _slot(6, 10));

    await _person('Lady with the garden', emoji: '🌳', firstMet: -2);
  }

  Future<void> _friends() async {
    final esther = await _person(
      'Esther Naliaka',
      emoji: '👵🏾',
      place: 'Second floor, Hurlingham flats',
      phone: '+254 700 000 004',
      pin: (latitude: -1.2960, longitude: 36.7990),
      firstMet: -30,
    );
    await _met(esther, -30, said: 'Loves the Psalms.', plan: _slot(1, 11));
    await _cover(esther, CoverRole.friend, 'Daniel');

    final samuel = await _person(
      'Samuel Kiptoo',
      emoji: '🧔🏾',
      place: 'Workshop behind the market',
      pin: (latitude: -1.3110, longitude: 36.7880),
      firstMet: -44,
    );
    await _met(samuel, -44, said: 'Fixes bicycles. Likes questions.');
    await _cover(samuel, CoverRole.owner, 'Ruth');
    await db.customStatement(
      "UPDATE people SET status = 'handed_over' WHERE id = ?1",
      [samuel],
    );
  }

  Future<void> _stopped() async {
    final alice = await _person(
      'Alice Moraa',
      emoji: '🏠',
      place: 'Corner house, Woodley',
      firstMet: -90,
    );
    await _met(alice, -90, said: 'Polite, but not interested now.');
    setClock(_day(-30, 12));
    await records.markDoNotReturn(alice);

    final asked = await _person(
      'Someone',
      emoji: '🚪',
      place: 'Black gate, 3 Kirichwa Lane',
      pin: (latitude: -1.2935, longitude: 36.7760),
      firstMet: -25,
    );
    setClock(_day(-4, 12));
    await records.markDoNotCall(asked);
  }
}

String _uuid() {
  final random = Random();
  String hex(int digits) =>
      [for (var i = 0; i < digits; i++) random.nextInt(16).toRadixString(16)]
          .join();
  return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
}

/// Three seconds of a quiet hum, as a sound file.
Uint8List _hum() {
  const rate = 8000, seconds = 3, size = rate * seconds;
  final bytes = Uint8List(44 + size);
  final data = ByteData.sublistView(bytes);
  void word(int at, String letters) => bytes.setAll(at, letters.codeUnits);
  word(0, 'RIFF');
  data.setUint32(4, 36 + size, Endian.little);
  word(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate, Endian.little)
    ..setUint16(32, 1, Endian.little)
    ..setUint16(34, 8, Endian.little);
  word(36, 'data');
  data.setUint32(40, size, Endian.little);
  for (var i = 0; i < size; i++) {
    bytes[44 + i] = 128 + (20 * sin(2 * pi * 220 * i / rate)).round();
  }
  return bytes;
}
