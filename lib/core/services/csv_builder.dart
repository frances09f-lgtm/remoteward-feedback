import '../../data/models/feedback_entry.dart';

/// Builds the export the assignment asks for, with the exact column set:
/// Device Owner, User Details, Bug/Issue, User Device, Description, Media Links.
class CsvBuilder {
  const CsvBuilder._();

  static const List<String> columns = <String>[
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description',
    'Media Links',
  ];

  static String build(List<FeedbackEntry> entries) {
    final List<List<String>> rows = <List<String>>[
      columns,
      for (final FeedbackEntry entry in entries)
        <String>[
          '${entry.ownerEmail}',
          entry.userDetails,
          entry.issueLabel,
          entry.deviceSummary,
          entry.description,
          entry.media.map((m) => m.path).join(' | '),
        ],
    ];
    return rows.map(_row).join('\r\n');
  }

  static String _row(List<String> cells) => cells.map(_escape).join(',');

  static String _escape(String value) {
    final String cleaned = value.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (cleaned.contains(',') || cleaned.contains('"') || cleaned.contains('\n')) {
      return '"${cleaned.replaceAll('"', '""')}"';
    }
    return cleaned;
  }

  static String fileNameFor(DateTime when) {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'remoteward-feedback-${when.year}${two(when.month)}${two(when.day)}-'
        '${two(when.hour)}${two(when.minute)}${two(when.second)}.csv';
  }
}
