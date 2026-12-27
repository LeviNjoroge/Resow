import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class PasteLinkPage extends StatelessWidget {
  const PasteLinkPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Paste a share link', back: true);
}
