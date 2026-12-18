import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Future<Database>? _databaseFuture;

  Future<Database> get database async {
    final future = _databaseFuture ??= _initializeDatabase();

    try {
      return await future;
    } catch (_) {
      if (identical(_databaseFuture, future)) {
        _databaseFuture = null;
      }

      rethrow;
    }
  }

  Future<Database> _initializeDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, 'fieldtrack.db');

    return openDatabase(
      path,
      version: 1,

      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE visits (
            id TEXT PRIMARY KEY,
            shop_name TEXT NOT NULL,
            outcome TEXT NOT NULL,
            note TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL,
            retry_count INTEGER NOT NULL DEFAULT 0,
            next_retry_at INTEGER,
            last_error TEXT
          )
        ''');

        await db.execute('''
          CREATE INDEX idx_visits_created_at
          ON visits(created_at)
        ''');

        await db.execute('''
          CREATE INDEX idx_visits_sync
          ON visits(sync_status, next_retry_at)
        ''');

        await db.execute('''
          CREATE TABLE remote_visits (
            id TEXT PRIMARY KEY,
            payload TEXT NOT NULL,
            received_at INTEGER NOT NULL
          )
        ''');
      },
    );
  }
}
