import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// Writes files into the public Downloads collection through Android's
/// MediaStore (API 29+), with a legacy external-storage fallback for older
/// devices.
///
/// The native side lives in `MainActivity.kt` on the channel below; doing it
/// there is what keeps the files visible in Downloads without asking for
/// broad storage permissions.
class MediaStoreService {
  static const MethodChannel _channel =
      MethodChannel('com.ambi.remoteward_feedback/media_store');

  /// Folder created inside Downloads for everything this app exports.
  static const String collection = 'RemoteWard Feedback';

  Future<String> saveFile({
    required String sourcePath,
    required String fileName,
    required String mimeType,
  }) async {
    final File file = File(sourcePath);
    if (!await file.exists()) {
      throw MediaStoreException('Missing file: $fileName');
    }
    try {
      final String? saved = await _channel.invokeMethod<String>('saveFile', <String, Object?>{
        'path': sourcePath,
        'fileName': fileName,
        'mimeType': mimeType,
        'relativeDir': collection,
      });
      if (saved == null || saved.isEmpty) {
        throw MediaStoreException('Android did not return a location for $fileName');
      }
      return saved;
    } on MissingPluginException {
      throw MediaStoreException('MediaStore is only available on Android.');
    } on PlatformException catch (error) {
      throw MediaStoreException(error.message ?? 'Could not save $fileName');
    }
  }

  /// Copies an attached file out of the cache into app storage so it survives
  /// until export.
  Future<String> persistAttachment({
    required String sourcePath,
    required String targetDirectory,
    required String fileName,
  }) async {
    final Directory dir = Directory(targetDirectory);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final String target = p.join(dir.path, fileName);
    await File(sourcePath).copy(target);
    return target;
  }
}

class MediaStoreException implements Exception {
  MediaStoreException(this.message);

  final String message;

  @override
  String toString() => message;
}
