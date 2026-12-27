import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class AcceptPage extends StatelessWidget {
  const AcceptPage({super.key, required this.token});

  final String token;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Shared with you', back: true);
}
