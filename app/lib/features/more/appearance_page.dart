import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Appearance', back: true);
}
