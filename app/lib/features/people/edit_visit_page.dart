import 'package:flutter/widgets.dart';

import '../placeholder/placeholder_page.dart';

class EditVisitPage extends StatelessWidget {
  const EditVisitPage({
    super.key,
    required this.personId,
    required this.visitId,
  });

  final String personId;
  final String visitId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderPage('Visit', back: true);
}
