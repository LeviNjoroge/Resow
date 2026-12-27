import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class HandBackPage extends StatelessWidget {
  const HandBackPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Hand back', back: true);
}
