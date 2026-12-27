import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class AddPersonPage extends StatelessWidget {
  const AddPersonPage({super.key, this.pin, this.restore});

  final ({double latitude, double longitude})? pin;

  /// The id of a Do not call person who is being brought back.
  final String? restore;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('New person', back: true);
}
