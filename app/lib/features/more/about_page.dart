import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('About', back: true);
}
