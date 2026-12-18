import '../core/database/app_database.dart';
import '../models/visit_model.dart';

abstract class VisitRepository {
  Future<void> insertVisit(Visit visit);

  Future<List<Visit>> getTodayVisits();

  Future<List<Visit>> getSyncQueue({bool force = false});

  Future<void> updateSyncStatus(
    String id,
    SyncStatus status, {
    int? retryCount,
    DateTime? nextRetryAt,
    String? error,
  });

  Future<void> recoverInterruptedSyncs();
}

class SQLiteVisitRepository implements VisitRepository {
  final AppDatabase appDatabase;

  SQLiteVisitRepository(this.appDatabase);

  @override
  Future<void> insertVisit(Visit visit) async {
    final db = await appDatabase.database;

    await db.insert('visits', visit.toMap());
  }

  @override
  Future<List<Visit>> getTodayVisits() async {
    final db = await appDatabase.database;

    final now = DateTime.now();

    final startOfDay = DateTime(now.year, now.month, now.day);

    final endOfDay = DateTime(now.year, now.month, now.day + 1);

    final result = await db.query(
      'visits',

      where: 'created_at >= ? AND created_at < ?',

      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],

      orderBy: 'created_at DESC',
    );

    return result.map(Visit.fromMap).toList();
  }

  @override
  Future<List<Visit>> getSyncQueue({bool force = false}) async {
    final db = await appDatabase.database;

    final now = DateTime.now().millisecondsSinceEpoch;

    final result = await db.query(
      'visits',

      where: force
          ? 'sync_status IN (?, ?)'
          : '''
            sync_status IN (?, ?)
            AND (
              next_retry_at IS NULL
              OR next_retry_at <= ?
            )
          ''',

      whereArgs: [
        SyncStatus.pending.name,
        SyncStatus.failed.name,
        if (!force) now,
      ],

      orderBy: 'created_at ASC',
    );

    return result.map(Visit.fromMap).toList();
  }

  @override
  Future<void> updateSyncStatus(
    String id,
    SyncStatus status, {
    int? retryCount,
    DateTime? nextRetryAt,
    String? error,
  }) async {
    final db = await appDatabase.database;

    await db.update(
      'visits',

      {
        'sync_status': status.name,

        if (retryCount != null) 'retry_count': retryCount,

        'next_retry_at': nextRetryAt?.millisecondsSinceEpoch,

        'last_error': error,
      },

      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> recoverInterruptedSyncs() async {
    final db = await appDatabase.database;

    await db.update(
      'visits',

      {
        'sync_status': SyncStatus.pending.name,
        'next_retry_at': null,
        'last_error': null,
      },

      where: 'sync_status = ?',

      whereArgs: [SyncStatus.syncing.name],
    );
  }
}
