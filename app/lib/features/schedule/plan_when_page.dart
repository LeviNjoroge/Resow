import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class PlanWhenPage extends StatelessWidget {
  const PlanWhenPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Plan a visit', back: true);
}
