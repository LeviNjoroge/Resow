import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class AllVisitsPage extends StatelessWidget {
  const AllVisitsPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('All visits', back: true);
}
