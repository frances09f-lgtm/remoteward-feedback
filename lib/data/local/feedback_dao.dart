import 'package:sqflite/sqflite.dart';

import '../models/device_owner.dart';
import '../models/feedback_entry.dart';
import 'app_database.dart';

/// All SQL lives here: the BLoCs never see a query.
class FeedbackDao {
  FeedbackDao(this._database);

  final AppDatabase _database;

  Future<DeviceOwner?> readDeviceOwner() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'device_owner',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DeviceOwner.fromMap(rows.first);
  }

  Future<void> claimDeviceOwner(DeviceOwner owner) async {
    final Database db = await _database.database;
    await db.insert(
      'device_owner',
      <String, Object?>{
        'id': 1,
        'uid': owner.uid,
        'email': owner.email,
        'display_name': owner.displayName,
        'claimed_at': owner.claimedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<FeedbackEntry> insertEntry(FeedbackEntry entry) async {
    final Database db = await _database.database;
    final int id = await db.insert('feedback_entries', entry.toMap());
    return entry.copyWith(id: id);
  }

  Future<List<FeedbackEntry>> readEntries({int limit = 200}) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'feedback_entries',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(FeedbackEntry.fromMap).toList();
  }

  Future<int> countEntries() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows =
        await db.rawQuery('SELECT COUNT(*) AS total FROM feedback_entries');
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<void> markExported(List<int> ids, DateTime exportedAt) async {
    if (ids.isEmpty) return;
    final Database db = await _database.database;
    final String placeholders = List<String>.filled(ids.length, '?').join(',');
    await db.update(
      'feedback_entries',
      <String, Object?>{'exported_at': exportedAt.toIso8601String()},
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }
}
