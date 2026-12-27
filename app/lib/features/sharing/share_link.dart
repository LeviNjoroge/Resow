import 'dart:convert';
import 'dart:typed_data';

const shareHost = 'resow.lensor.tech';

/// Not a whole Resow link.
class BadShareLink implements Exception {
  const BadShareLink();
}

/// `https://resow.lensor.tech/s/<token>#<key>`. The part after # stays on the
/// two devices: browsers never send it, and nor does the app.
class ShareLink {
  ShareLink({required this.token, required this.key})
    : assert(key.length == 32);

  /// Finds the link in whatever was pasted, such as a whole message.
  factory ShareLink.parse(String text) {
    final found = RegExp(
      '(?:^|[^\\w.])(?:app\\.)?${RegExp.escape(shareHost)}/(?:#/)?s/'
      r'([\w-]{43})/?#([\w-]{43})(?![\w-])',
    ).firstMatch(text);
    if (found == null) throw const BadShareLink();
    try {
      return ShareLink(token: found[1]!, key: base64Url.decode('${found[2]}='));
    } on FormatException {
      throw const BadShareLink();
    }
  }

  final String token;
  final Uint8List key;

  /// Never print or keep this.
  String get address =>
      'https://$shareHost/s/$token#${base64Url.encode(key).replaceAll('=', '')}';
}
