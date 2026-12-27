import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Welcome', back: true);
}
