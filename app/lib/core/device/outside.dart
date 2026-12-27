import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens another app. False when no app can. Tests use a stand-in.
final openOutsideProvider = Provider<Future<bool> Function(Uri address)>(
  (ref) => (address) async {
    try {
      return await launchUrl(address, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  },
);

/// Spaces and dashes are only for reading.
String _number(String phone) => phone.replaceAll(RegExp(r'[^\d+*#,;]'), '');

Uri callAddress(String phone) => Uri(scheme: 'tel', path: _number(phone));

Uri messageAddress(String phone) => Uri(scheme: 'sms', path: _number(phone));

/// Opens the map app with only the place: never a name, which the map's maker
/// would then receive. The pin wins over the words.
Uri directionsAddress({
  ({double latitude, double longitude})? pin,
  String? place,
}) {
  final to = pin == null ? place! : '${pin.latitude},${pin.longitude}';
  if (!kIsWeb) {
    return Uri.parse('geo:0,0?q=${Uri.encodeComponent(to)}');
  }
  return defaultTargetPlatform == TargetPlatform.iOS
      ? Uri.https('maps.apple.com', '/', {'daddr': to})
      : Uri.https('www.google.com', '/maps/dir/', {
          'api': '1',
          'destination': to,
        });
}
