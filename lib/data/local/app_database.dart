import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the SQLite connection and the schema.
///
/// Two tables: `device_owner` (exactly one row, the account that claimed this
/// install) and `feedback_entries` (one row per submission, media stored as a
/// JSON array of saved file descriptors).
class AppDatabase {
  static const String _fileName = 'remoteward_feedback.db';
  static const int _version = 1;

  Database? _database;

  Future<Database> get database async {
    final Database? open = _database;
    if (open != null) return open;
    final String path = p.join(await getDatabasesPath(), _fileName);
    final Database created = await openDatabase(
      path,
      version: _version,
      onConfigure: (Database db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
    );
    _database = created;
    return created;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE device_owner (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        uid TEXT NOT NULL,
        email TEXT NOT NULL,
        display_name TEXT,
        claimed_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE feedback_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        created_at TEXT NOT NULL,
        owner_uid TEXT NOT NULL,
        owner_email TEXT NOT NULL,
        submitter_name TEXT NOT NULL,
        submitter_email TEXT NOT NULL,
        submitter_contact TEXT NOT NULL,
        issue_type TEXT NOT NULL,
        issue_title TEXT NOT NULL,
        description TEXT NOT NULL,
        device_summary TEXT NOT NULL,
        media_paths TEXT NOT NULL,
        media_count INTEGER NOT NULL DEFAULT 0,
        exported_at TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_feedback_created_at ON feedback_entries (created_at DESC)',
    );
  }

  Future<void> close() async {
    final Database? open = _database;
    _database = null;
    await open?.close();
  }
}
