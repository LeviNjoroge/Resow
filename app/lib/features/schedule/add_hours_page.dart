import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class AddHoursPage extends StatelessWidget {
  const AddHoursPage({super.key, required this.date});

  final String date;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Hours', back: true);
}
