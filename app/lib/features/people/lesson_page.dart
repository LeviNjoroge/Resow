import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class LessonPage extends StatelessWidget {
  const LessonPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Lesson', back: true);
}
