import '../models/visit_model.dart';
import '../repositories/visit_repository.dart';
import 'sync_api.dart';

class SyncService {
  final VisitRepository repository;
  final SyncApi api;
  final Future<bool> Function() isOnline;
  final DateTime Function() clock;

  bool _isRunning = false;

  bool get isRunning => _isRunning;

  SyncService({
    required this.repository,
    required this.api,
    required this.isOnline,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  static Duration retryDelay(int retryCount) {
    final exponent =
        (retryCount - 1).clamp(0, 6).toInt();

    final seconds = 5 * (1 << exponent);

    return Duration(
      seconds: seconds > 300 ? 300 : seconds,
    );
  }

  Future<void> _notify(
    Future<void> Function()? onChanged,
  ) async {
    try {
      await onChanged?.call();
    } catch (_) {
      // UI refresh failure must not interrupt uploads.
    }
  }

  Future<void> syncPendingVisits({
    bool force = false,
    Future<void> Function()? onChanged,
  }) async {
    if (_isRunning) return;

    _isRunning = true;

    try {
      // Recover any unfinished local sync state.
      await repository.recoverInterruptedSyncs();

      if (!await isOnline()) return;

      final visits = await repository.getSyncQueue(
        force: force,
      );

      for (final visit in visits) {
        if (!await isOnline()) break;

        await repository.updateSyncStatus(
          visit.id,
          SyncStatus.syncing,
        );

        await _notify(onChanged);

        try {
          await api.uploadVisit(visit).timeout(
            const Duration(seconds: 15),
          );
        } catch (error) {
          final retryCount = visit.retryCount + 1;

          await repository.updateSyncStatus(
            visit.id,
            SyncStatus.failed,

            retryCount: retryCount,

            nextRetryAt: clock().add(
              retryDelay(retryCount),
            ),

            error: error.toString(),
          );

          await _notify(onChanged);

          continue;
        }

        await repository.updateSyncStatus(
          visit.id,
          SyncStatus.synced,
          retryCount: 0,
        );

        await _notify(onChanged);
      }
    } finally {
      _isRunning = false;

      await _notify(onChanged);
    }
  }
}