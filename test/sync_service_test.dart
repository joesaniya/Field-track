import 'package:flutter_test/flutter_test.dart';

import 'package:shop_app/models/visit_model.dart';
import 'package:shop_app/repositories/visit_repository.dart';
import 'package:shop_app/services/sync_api.dart';
import 'package:shop_app/services/sync_service.dart';

class FakeVisitRepository implements VisitRepository {
  final Map<String, Visit> records = {};

  DateTime now = DateTime(2026, 1, 1, 10);

  @override
  Future<void> insertVisit(Visit visit) async {
    records[visit.id] = visit;
  }

  @override
  Future<List<Visit>> getTodayVisits() async {
    return records.values.toList();
  }

  @override
  Future<List<Visit>> getSyncQueue({bool force = false}) async {
    return records.values.where((visit) {
      final needsSync =
          visit.syncStatus == SyncStatus.pending ||
          visit.syncStatus == SyncStatus.failed;

      final retryAllowed =
          force ||
          visit.nextRetryAt == null ||
          !visit.nextRetryAt!.isAfter(now);

      return needsSync && retryAllowed;
    }).toList();
  }

  @override
  Future<void> updateSyncStatus(
    String id,
    SyncStatus status, {
    int? retryCount,
    DateTime? nextRetryAt,
    String? error,
  }) async {
    final oldVisit = records[id]!;

    records[id] = Visit(
      id: oldVisit.id,
      shopName: oldVisit.shopName,
      outcome: oldVisit.outcome,
      note: oldVisit.note,
      createdAt: oldVisit.createdAt,
      syncStatus: status,
      retryCount: retryCount ?? oldVisit.retryCount,
      nextRetryAt: nextRetryAt,
      lastError: error,
    );
  }

  @override
  Future<void> recoverInterruptedSyncs() async {
    final interrupted = records.values
        .where((visit) => visit.syncStatus == SyncStatus.syncing)
        .toList();

    for (final visit in interrupted) {
      await updateSyncStatus(visit.id, SyncStatus.pending);
    }
  }
}

class FakeSyncApi implements SyncApi {
  int attempts = 0;

  bool shouldFail = false;

  final Set<String> uploadedIds = {};

  @override
  Future<void> uploadVisit(Visit visit) async {
    attempts++;

    if (shouldFail) {
      throw Exception('Temporary network failure');
    }

    uploadedIds.add(visit.id);
  }
}

void main() {
  late FakeVisitRepository repository;
  late FakeSyncApi api;
  late SyncService service;
  late bool online;

  setUp(() async {
    repository = FakeVisitRepository();
    api = FakeSyncApi();
    online = true;

    service = SyncService(
      repository: repository,
      api: api,
      isOnline: () async => online,
      clock: () => repository.now,
    );

    await repository.insertVisit(
      Visit(
        id: 'visit-001',
        shopName: 'Green Valley Stores',
        outcome: VisitOutcome.successful,
        note: 'Order discussion completed.',
        createdAt: repository.now,
      ),
    );
  });

  test('Offline visits remain pending without API calls', () async {
    online = false;

    await service.syncPendingVisits();

    expect(repository.records['visit-001']!.syncStatus, SyncStatus.pending);

    expect(api.attempts, 0);
  });

  test('Pending visit synchronizes when online', () async {
    await service.syncPendingVisits();

    expect(repository.records['visit-001']!.syncStatus, SyncStatus.synced);

    expect(api.attempts, 1);
  });

  test('Failed sync schedules retry without losing visit', () async {
    api.shouldFail = true;

    await service.syncPendingVisits();

    final visit = repository.records['visit-001']!;

    expect(visit.syncStatus, SyncStatus.failed);
    expect(visit.retryCount, 1);
    expect(visit.shopName, 'Green Valley Stores');

    expect(visit.nextRetryAt, repository.now.add(const Duration(seconds: 5)));
  });

  test('Retry waits until backoff expires and then succeeds', () async {
    api.shouldFail = true;

    await service.syncPendingVisits();

    api.shouldFail = false;

    // Retry is not due yet.
    await service.syncPendingVisits();

    expect(api.attempts, 1);

    repository.now = repository.now.add(const Duration(seconds: 5));

    await service.syncPendingVisits();

    expect(api.attempts, 2);

    expect(repository.records['visit-001']!.syncStatus, SyncStatus.synced);

    expect(repository.records['visit-001']!.retryCount, 0);
  });

  test('Synced visits are not uploaded again', () async {
    await service.syncPendingVisits();
    await service.syncPendingVisits();

    expect(api.attempts, 1);
    expect(api.uploadedIds.length, 1);
  });

  test('Interrupted synchronization is recovered', () async {
    await repository.updateSyncStatus('visit-001', SyncStatus.syncing);

    await repository.recoverInterruptedSyncs();

    expect(repository.records['visit-001']!.syncStatus, SyncStatus.pending);

    await service.syncPendingVisits();

    expect(repository.records['visit-001']!.syncStatus, SyncStatus.synced);
  });

  test('Concurrent sync calls do not duplicate uploads', () async {
    await Future.wait([
      service.syncPendingVisits(),
      service.syncPendingVisits(),
    ]);

    expect(api.attempts, 1);
  });

  test('Exponential backoff is capped at five minutes', () {
    expect(SyncService.retryDelay(1), const Duration(seconds: 5));

    expect(SyncService.retryDelay(2), const Duration(seconds: 10));

    expect(SyncService.retryDelay(100), const Duration(minutes: 5));
  });
}
