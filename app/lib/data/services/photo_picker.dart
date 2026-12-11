import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// Shrunk on the phone before sending, to save data; the server re-encodes it
// again and removes what the phone left (such as its GPS position).
const _longestSide = 1600.0;
const _quality = 82;

enum PhotoSource { camera, gallery }

/// Takes a photo or picks one, with the phone's own camera and photo picker,
/// which need no extra permission.
abstract interface class PhotoPicker {
  /// The photo's bytes, or null when the person cancelled.
  Future<List<int>?> pick(PhotoSource source);
}

class DevicePhotoPicker implements PhotoPicker {
  const new();

  @override
  Future<List<int>?> pick(PhotoSource source) async {
    final file = await ImagePicker().pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: _longestSide,
      maxHeight: _longestSide,
      imageQuality: _quality,
    );
    return file == null ? null : await file.readAsBytes();
  }
}

final Provider<PhotoPicker> photoPickerProvider = Provider<PhotoPicker>(
  (ref) => const DevicePhotoPicker(),
);
