import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward_feedback/core/services/csv_builder.dart';
import 'package:remoteward_feedback/data/models/feedback_entry.dart';
import 'package:remoteward_feedback/data/models/media_item.dart';

void main() {
  group('CsvBuilder', () {
    test('writes the required header in order', () {
      final String csv = CsvBuilder.build(const <FeedbackEntry>[]);
      expect(
        csv,
        'Device Owner,User Details,Bug/Issue,User Device,Description,Media Links',
      );
    });

    test('quotes commas, quotes and newlines', () {
      final FeedbackEntry entry = FeedbackEntry(
        createdAt: DateTime(2026, 12, 16, 19, 5),
        ownerEmail: 'owner@example.com',
        ownerUid: 'uid-1',
        submitterName: 'Abhi, A',
        submitterEmail: 'abhi@example.com',
        submitterContact: '+91 90000 00000',
        issueType: 'Bug',
        issueTitle: 'Export "freezes"',
        description: 'Line one\nline two',
        deviceSummary: 'OnePlus 11, Android 15 (API 35)',
        media: const <MediaItem>[
          MediaItem(
            path: 'Downloads/RemoteWard Feedback/shot.png',
            fileName: 'shot.png',
            mimeType: 'image/png',
            bytes: 1024,
          ),
        ],
      );
      final String csv = CsvBuilder.build(<FeedbackEntry>[entry]);
      final List<String> rows = csv.split('\r\n');
      expect(rows.length, 2);
      expect(rows[1], contains('"Abhi, A | abhi@example.com'));
      expect(rows[1], contains('"Export ""freezes"""'));
      expect(rows[1], contains('"Line one\nline two"'));
      expect(rows[1], contains('Downloads/RemoteWard Feedback/shot.png'));
    });
  });
}
