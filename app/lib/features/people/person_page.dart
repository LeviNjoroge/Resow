import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Person', back: true);
}
