/// A file the reporter attached to a feedback entry.
class MediaItem {
  const MediaItem({
    required this.path,
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  final String path;
  final String fileName;
  final String mimeType;
  final int bytes;

  bool get isVideo => mimeType.startsWith('video/');

  String get sizeLabel {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).round()} KB';
    }
    return '$bytes B';
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'path': path,
        'fileName': fileName,
        'mimeType': mimeType,
        'bytes': bytes,
      };

  factory MediaItem.fromJson(Map<String, Object?> json) => MediaItem(
        path: json['path'] as String? ?? '',
        fileName: json['fileName'] as String? ?? '',
        mimeType: json['mimeType'] as String? ?? 'application/octet-stream',
        bytes: (json['bytes'] as num?)?.toInt() ?? 0,
      );
}
