import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class ItemsPage extends StatelessWidget {
  const ItemsPage({super.key, required this.personId, required this.visitId});

  final String personId;
  final String visitId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Left or shown', back: true);
}
