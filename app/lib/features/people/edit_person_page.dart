import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class EditPersonPage extends StatelessWidget {
  const EditPersonPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Edit', back: true);
}
