import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a file to the phone's share sheet (WhatsApp, email, Drive...).
abstract interface class FileSharer {
  Future<void> sharePdf(Uint8List bytes, String filename);
}

class SystemFileSharer implements FileSharer {
  const new();

  @override
  Future<void> sharePdf(Uint8List bytes, String filename) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
        fileNameOverrides: [filename],
      ),
    );
  }
}

final Provider<FileSharer> fileSharerProvider = Provider<FileSharer>(
  (ref) => const SystemFileSharer(),
);
