import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class TakeBackPage extends StatelessWidget {
  const TakeBackPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('With a friend', back: true);
}
