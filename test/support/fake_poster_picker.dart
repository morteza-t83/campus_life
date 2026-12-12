import 'dart:typed_data';

import 'package:campus_life/media/poster_picker.dart';

class FakePosterPicker implements PosterPicker {
  Uint8List? bytes;
  bool fails = false;
  @override
  Future<Uint8List?> pick() async {
    if (fails) throw StateError('selection failed');
    return bytes;
  }
}
