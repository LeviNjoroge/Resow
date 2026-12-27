import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class SharePage extends StatelessWidget {
  const SharePage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Share', back: true);
}
