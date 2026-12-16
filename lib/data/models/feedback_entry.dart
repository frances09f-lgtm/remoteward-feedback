import 'dart:convert';

import 'media_item.dart';

/// One saved piece of feedback: who sent it, what it is, what device it came
/// from and which media files were exported alongside it.
class FeedbackEntry {
  const FeedbackEntry({
    this.id,
    required this.createdAt,
    required this.ownerEmail,
    required this.ownerUid,
    required this.submitterName,
    required this.submitterEmail,
    required this.submitterContact,
    required this.issueType,
    required this.issueTitle,
    required this.description,
    required this.deviceSummary,
    required this.media,
    this.exportedAt,
  });

  final int? id;
  final DateTime createdAt;
  final String ownerEmail;
  final String ownerUid;
  final String submitterName;
  final String submitterEmail;
  final String submitterContact;
  final String issueType;
  final String issueTitle;
  final String description;
  final String deviceSummary;
  final List<MediaItem> media;
  final DateTime? exportedAt;

  String get userDetails =>
      '$submitterName | $submitterEmail | $submitterContact';

  String get issueLabel => '$issueType: $issueTitle';

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'created_at': createdAt.toIso8601String(),
        'owner_uid': ownerUid,
        'owner_email': ownerEmail,
        'submitter_name': submitterName,
        'submitter_email': submitterEmail,
        'submitter_contact': submitterContact,
        'issue_type': issueType,
        'issue_title': issueTitle,
        'description': description,
        'device_summary': deviceSummary,
        'media_paths': jsonEncode(media.map((MediaItem m) => m.toJson()).toList()),
        'media_count': media.length,
        'exported_at': exportedAt?.toIso8601String(),
      };

  factory FeedbackEntry.fromMap(Map<String, Object?> map) {
    final Object? rawMedia = map['media_paths'];
    final List<MediaItem> media = <MediaItem>[];
    if (rawMedia is String && rawMedia.isNotEmpty) {
      final Object? decoded = jsonDecode(rawMedia);
      if (decoded is List) {
        for (final Object? item in decoded) {
          if (item is Map<String, dynamic>) {
            media.add(MediaItem.fromJson(item));
          }
        }
      }
    }
    return FeedbackEntry(
      id: (map['id'] as num?)?.toInt(),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      ownerUid: map['owner_uid'] as String? ?? '',
      ownerEmail: map['owner_email'] as String? ?? '',
      submitterName: map['submitter_name'] as String? ?? '',
      submitterEmail: map['submitter_email'] as String? ?? '',
      submitterContact: map['submitter_contact'] as String? ?? '',
      issueType: map['issue_type'] as String? ?? '',
      issueTitle: map['issue_title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      deviceSummary: map['device_summary'] as String? ?? '',
      media: media,
      exportedAt: DateTime.tryParse(map['exported_at'] as String? ?? ''),
    );
  }

  FeedbackEntry copyWith({int? id, List<MediaItem>? media, DateTime? exportedAt}) =>
      FeedbackEntry(
        id: id ?? this.id,
        createdAt: createdAt,
        ownerEmail: ownerEmail,
        ownerUid: ownerUid,
        submitterName: submitterName,
        submitterEmail: submitterEmail,
        submitterContact: submitterContact,
        issueType: issueType,
        issueTitle: issueTitle,
        description: description,
        deviceSummary: deviceSummary,
        media: media ?? this.media,
        exportedAt: exportedAt ?? this.exportedAt,
      );
}
