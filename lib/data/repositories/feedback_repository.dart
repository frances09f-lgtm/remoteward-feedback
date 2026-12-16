import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/services/csv_builder.dart';
import '../../core/services/device_info_service.dart';
import '../../core/services/media_store_service.dart';
import '../local/feedback_dao.dart';
import '../models/feedback_entry.dart';
import '../models/media_item.dart';

/// The database service layer the brief asks for: everything above this line
/// works with models, everything below it with SQL, files and MediaStore.
class FeedbackRepository {
  FeedbackRepository({
    required FeedbackDao dao,
    required MediaStoreService mediaStore,
    required DeviceInfoService deviceInfo,
  })  : _dao = dao,
        _mediaStore = mediaStore,
        _deviceInfo = deviceInfo;

  final FeedbackDao _dao;
  final MediaStoreService _mediaStore;
  final DeviceInfoService _deviceInfo;

  Future<String> deviceSummary() => _deviceInfo.describe();

  Future<List<FeedbackEntry>> entries() => _dao.readEntries();

  Future<int> count() => _dao.countEntries();

  /// Copies the attached media into Downloads, then stores the entry with the
  /// locations the files actually landed at.
  Future<FeedbackEntry> submit(FeedbackEntry entry) async {
    final List<MediaItem> saved = <MediaItem>[];
    for (final MediaItem item in entry.media) {
      final String location = await _mediaStore.saveFile(
        sourcePath: item.path,
        fileName: item.fileName,
        mimeType: item.mimeType,
      );
      saved.add(MediaItem(
        path: location,
        fileName: item.fileName,
        mimeType: item.mimeType,
        bytes: item.bytes,
      ));
    }
    return _dao.insertEntry(entry.copyWith(media: saved));
  }

  /// Writes every stored entry to a CSV in Downloads and marks the rows as
  /// exported. Callers must pass the biometric gate before calling this.
  Future<CsvExportResult> exportCsv() async {
    final List<FeedbackEntry> entries = await _dao.readEntries();
    if (entries.isEmpty) {
      throw const CsvExportException('There is no feedback to export yet.');
    }
    final DateTime now = DateTime.now();
    final String csv = CsvBuilder.build(entries);
    final Directory temp = await getTemporaryDirectory();
    final String fileName = CsvBuilder.fileNameFor(now);
    final File file = File(p.join(temp.path, fileName));
    await file.writeAsString(csv, flush: true);
    final String location = await _mediaStore.saveFile(
      sourcePath: file.path,
      fileName: fileName,
      mimeType: 'text/csv',
    );
    await _dao.markExported(
      entries.map((FeedbackEntry e) => e.id).whereType<int>().toList(),
      now,
    );
    return CsvExportResult(
      location: location,
      rowCount: entries.length,
      exportedAt: now,
    );
  }
}

class CsvExportResult {
  const CsvExportResult({
    required this.location,
    required this.rowCount,
    required this.exportedAt,
  });

  final String location;
  final int rowCount;
  final DateTime exportedAt;
}

class CsvExportException implements Exception {
  const CsvExportException(this.message);

  final String message;

  @override
  String toString() => message;
}
