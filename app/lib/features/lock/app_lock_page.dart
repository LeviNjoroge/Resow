import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class AppLockPage extends StatelessWidget {
  const AppLockPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('App lock', back: true);
}
