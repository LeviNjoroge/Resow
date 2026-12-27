import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Search', back: true);
}
