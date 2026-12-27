import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Back up', back: true);
}
