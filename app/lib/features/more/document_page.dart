import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class DocumentPage extends StatelessWidget {
  const DocumentPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Document', back: true);
}
