import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Reminders', back: true);
}
