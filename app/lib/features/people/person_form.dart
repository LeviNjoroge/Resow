import 'dart:typed_data';

import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/people_repository.dart';
import '../../core/device/picture.dart';
import '../../core/routing/routes.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_switch.dart';
import '../log_visit/time_sheet.dart';
import '../records.dart';
import '../when.dart';
import 'choice_sheet.dart';
import 'choose_day_page.dart';
import 'person_picture.dart';
import 'person_words.dart';
import 'picture_sheet.dart';

/// What is on the Add person or Edit page before it is saved.
class PersonForm {
  PersonForm({this.original, this.stage = Stage.returnVisit})
    : name = TextEditingController(text: original?.name),
      place = TextEditingController(
        text: original == null ? null : placeOf(original),
      ),
      phone = TextEditingController(text: original?.phone),
      pin = original?.pin,
      avatar = original?.avatar,
      bestDay = original?.bestDay,
      bestTime = original?.bestTime,
      firstMet = original?.firstVisitOn,
      gender = original?.gender {
    _before = _all();
  }

  final PersonDetails? original;
  final TextEditingController name;
  final TextEditingController place;
  final TextEditingController phone;
  ({double latitude, double longitude})? pin;
  Avatar? avatar;

  /// A picture just chosen, which is not stored yet.
  Uint8List? picture;
  int? bestDay;
  ({int hour, int minute})? bestTime;
  DateTime? firstMet;
  Gender? gender;
  Stage stage;

  /// Whether Add person shows more than the name, picture and place.
  var full = false;

  late final Object _before;

  Object _all() => (
    (name.text, place.text, phone.text, pin, avatar, picture),
    (bestDay, bestTime, firstMet, gender, stage),
  );

  bool get isChanged => _all() != _before;

  /// The address stays where it was read from, and what has no field here,
  /// such as an email address from a friend, is kept.
  PersonDetails details() {
    final notes = original?.address == null && original?.locationNotes != null;
    return PersonDetails(
      name: name.text,
      gender: gender,
      phone: phone.text,
      email: original?.email,
      address: notes ? null : place.text,
      locationNotes: notes ? place.text : original?.locationNotes,
      pin: pin,
      avatar: avatar ?? (kind: AvatarKind.emoji, value: defaultEmoji),
      firstVisitOn: firstMet,
      bestDay: bestDay,
      bestTime: bestDay == null ? null : bestTime,
    );
  }

  void dispose() {
    name.dispose();
    place.dispose();
    phone.dispose();
  }
}

/// Forms left for the map to choose a place, by person, or by an empty id for
/// someone new. Kept in memory only.
final waitingFormsProvider = Provider((ref) => <String, PersonForm>{});

/// Every field of the form, in the order of the drawings.
class PersonFields extends ConsumerWidget {
  const PersonFields({
    super.key,
    required this.form,
    required this.editing,
    required this.onChanged,
    required this.onLeaveForMap,
    required this.onProblem,
  });

  final PersonForm form;
  final bool editing;
  final VoidCallback onChanged;

  /// Called before the map opens, so the page can hand its form over.
  final VoidCallback onLeaveForMap;
  final ValueChanged<String> onProblem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(clockProvider)();
    final when = When.of(context, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RsNoteField(
          label: editing ? 'Name' : 'Name, or anything that helps you remember',
          controller: form.name,
          capitals: TextCapitalization.words,
        ),
        const SizedBox(height: Space.s20),
        RsSettingRow(
          label: 'Picture',
          value: form.picture != null || form.avatar?.kind == AvatarKind.photo
              ? 'A picture'
              : form.avatar?.value ?? defaultEmoji,
          onTap: () => _picture(context, ref),
        ),
        RsSettingRow(
          label: 'Place',
          value: form.pin == null ? 'Pin this spot' : 'Pinned',
          onTap: () => _place(context),
        ),
        if (editing || form.full) ...[
          const SizedBox(height: Space.s12),
          RsNoteField(label: 'How to find them', controller: form.place),
          const SizedBox(height: 24),
          RsNoteField(
            label: 'Phone',
            controller: form.phone,
            keyboard: TextInputType.phone,
          ),
          const SizedBox(height: Space.s12),
          RsSettingRow(
            label: 'Best time',
            value: when.best(form.bestDay, form.bestTime),
            onTap: () => _best(context, when),
          ),
          RsSettingRow(
            label: 'First met',
            value: _firstMet(when),
            onTap: () => _chooseFirstMet(context, now),
          ),
          RsSettingRow(
            label: 'Gender',
            value: switch (form.gender) {
              Gender.female => 'Woman',
              Gender.male => 'Man',
              null => 'Not set',
            },
            onTap: () => _gender(context),
          ),
          if (editing) ...[
            const SizedBox(height: 24),
            RsSwitch(
              name: 'Kind',
              options: const ['Return visit', 'Bible study'],
              chosen: form.stage.index,
              onChosen: (i) => _set(() => form.stage = Stage.values[i]),
            ),
          ] else
            RsSettingRow(
              label: 'Kind',
              value: form.stage == Stage.study ? 'Bible study' : 'Return visit',
              onTap: () => _kind(context),
            ),
        ],
      ],
    );
  }

  void _set(VoidCallback change) {
    change();
    onChanged();
  }

  String _firstMet(When when) {
    final day = form.firstMet;
    if (day == null) return 'Not set';
    final now = when.now;
    return (day.year, day.month, day.day) == (now.year, now.month, now.day)
        ? 'Today'
        : when.day(DateTime(day.year, day.month, day.day, 12));
  }

  Future<void> _picture(BuildContext context, WidgetRef ref) async {
    final choice = await showPictureSheet(
      context,
      gender: form.gender,
      chosen: form.picture == null ? form.avatar?.value ?? defaultEmoji : null,
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case ChosenEmoji(:final emoji):
        _set(() {
          form
            ..avatar = (kind: AvatarKind.emoji, value: emoji)
            ..picture = null;
        });
      case AnotherEmoji():
        final emoji = await Navigator.of(context)
            .push(risingRoute<String>(context, (_) => const EmojiPage()));
        if (emoji == null) return;
        _set(() {
          form
            ..avatar = (kind: AvatarKind.customEmoji, value: emoji)
            ..picture = null;
        });
      case APicture():
        try {
          final picture = await ref.read(choosePictureProvider)();
          if (picture != null) _set(() => form.picture = picture);
        } catch (_) {
          onProblem('That picture could not be opened. Try another one.');
        }
    }
  }

  Future<void> _place(BuildContext context) async {
    var move = true;
    if (form.pin != null) {
      final choice = await showChoiceSheet(
        context,
        title: 'Place',
        options: const ['Pin another spot', 'Remove the pin'],
      );
      if (choice == null || !context.mounted) return;
      move = choice == 0;
    }
    if (!move) return _set(() => form.pin = null);
    // The map places pins, then comes back here with one.
    onLeaveForMap();
    context.go(Routes.map);
  }

  Future<void> _best(BuildContext context, When when) async {
    final day = await showChoiceSheet(
      context,
      title: 'Best time',
      options: ['No best time', ...weekdays],
      chosen: form.bestDay ?? 0,
    );
    if (day == null || !context.mounted) return;
    if (day == 0) return _set(() => form.bestDay = form.bestTime = null);
    _set(() => form.bestDay = day);
    final time = await showTimeSheet(
      context,
      when: when,
      hour: form.bestTime?.hour ?? 14,
      minute: form.bestTime?.minute ?? 0,
    );
    if (time != null) {
      _set(() => form.bestTime = (hour: time.$1, minute: time.$2));
    }
  }

  Future<void> _chooseFirstMet(BuildContext context, DateTime now) async {
    final day = await Navigator.of(context).push(
      risingRoute<DateTime>(
        context,
        (_) => ChooseDayPage(
          title: 'First met',
          start: form.firstMet ?? now,
          today: now,
        ),
      ),
    );
    if (day != null) _set(() => form.firstMet = day);
  }

  Future<void> _gender(BuildContext context) async {
    final choice = await showChoiceSheet(
      context,
      title: 'Gender',
      options: const ['Woman', 'Man', 'Not set'],
      chosen: form.gender?.index ?? 2,
    );
    if (choice == null) return;
    _set(() => form.gender = choice == 2 ? null : Gender.values[choice]);
  }

  Future<void> _kind(BuildContext context) async {
    final choice = await showChoiceSheet(
      context,
      title: 'Kind',
      options: const ['Return visit', 'Bible study'],
      chosen: form.stage.index,
    );
    if (choice != null) _set(() => form.stage = Stage.values[choice]);
  }
}
