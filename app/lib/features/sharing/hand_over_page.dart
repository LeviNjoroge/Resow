import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class HandOverPage extends StatelessWidget {
  const HandOverPage({super.key, this.personId});

  final String? personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Hand over', back: true);
}
