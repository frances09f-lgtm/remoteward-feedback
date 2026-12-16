import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/di/injection.dart';
import '../../core/services/media_store_service.dart';
import '../../core/utils/mime_helper.dart';
import '../../data/models/media_item.dart';

/// Picks images or a video and copies them into app storage so the files are
/// still there when the report is submitted.
class MediaPicker {
  MediaPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<List<MediaItem>> pickImages() async {
    final List<XFile> files = await _picker.pickMultiImage(requestFullMetadata: false);
    return _persist(files);
  }

  Future<List<MediaItem>> pickVideo() async {
    final XFile? file =
        await _picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(minutes: 3));
    if (file == null) return <MediaItem>[];
    return _persist(<XFile>[file]);
  }

  Future<List<MediaItem>> pickFromCamera() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 88,
      requestFullMetadata: false,
    );
    if (file == null) return <MediaItem>[];
    return _persist(<XFile>[file]);
  }

  Future<List<MediaItem>> _persist(List<XFile> files) async {
    if (files.isEmpty) return <MediaItem>[];
    final Directory documents = await getApplicationDocumentsDirectory();
    final String folder = p.join(documents.path, 'attachments');
    final MediaStoreService store = getIt<MediaStoreService>();
    final List<MediaItem> items = <MediaItem>[];
    for (final XFile file in files) {
      final String fileName =
          '${DateTime.now().millisecondsSinceEpoch}-${p.basename(file.path)}';
      final String stored = await store.persistAttachment(
        sourcePath: file.path,
        targetDirectory: folder,
        fileName: fileName,
      );
      items.add(MediaItem(
        path: stored,
        fileName: p.basename(stored),
        mimeType: mimeTypeForPath(stored),
        bytes: await File(stored).length(),
      ));
    }
    return items;
  }
}
