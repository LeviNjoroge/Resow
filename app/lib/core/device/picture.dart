import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as image;
import 'package:image_picker/image_picker.dart';

import 'files_native.dart' if (dart.library.js_interop) 'files_web.dart';

/// The chosen file is not a picture that this device can open.
class NotAPicture implements Exception {
  const NotAPicture();
}

/// Lets someone choose one picture and answers with a small copy of it, or
/// null when they chose none. The app never sees their other pictures, so it
/// needs no permission for them.
final choosePictureProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final chosen = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (chosen == null) return null;
    try {
      return await smallPicture(await chosen.readAsBytes());
    } finally {
      await forgetFile(chosen.path);
    }
  },
);

const _longest = 512;

/// A JPEG of at most 512 by 512. It is drawn afresh, so nothing the camera
/// wrote into the file, such as where it was taken, comes along.
Future<Uint8List> smallPicture(Uint8List file) async {
  final ui.Image drawn;
  try {
    // Opened by the device, which also turns it the right way up.
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(file),
      getTargetSize: (width, height) =>
          switch (width > height ? width : height) {
            <= _longest => const ui.TargetImageSize(),
            _ when width > height => const ui.TargetImageSize(width: _longest),
            _ => const ui.TargetImageSize(height: _longest),
          },
    );
    drawn = (await codec.getNextFrame()).image;
    codec.dispose();
  } catch (_) {
    throw const NotAPicture();
  }
  final width = drawn.width, height = drawn.height;
  final data = await drawn.toByteData();
  drawn.dispose();
  if (data == null) throw const NotAPicture();
  final pixels = data.buffer.asUint8List(data.offsetInBytes);
  // JPEG has no see-through parts, so they become white.
  for (var i = 0; i < pixels.length; i += 4) {
    final white = 255 - pixels[i + 3];
    if (white == 0) continue;
    pixels[i] += white;
    pixels[i + 1] += white;
    pixels[i + 2] += white;
    pixels[i + 3] = 255;
  }
  var copy = image.Image.fromBytes(
    width: width,
    height: height,
    bytes: pixels.buffer,
    bytesOffset: pixels.offsetInBytes,
    numChannels: 4,
  );
  if (width > _longest || height > _longest) {
    copy = image.copyResize(
      copy,
      width: width >= height ? _longest : null,
      height: width < height ? _longest : null,
      interpolation: image.Interpolation.average,
    );
  }
  return image.encodeJpg(copy, quality: 85);
}
