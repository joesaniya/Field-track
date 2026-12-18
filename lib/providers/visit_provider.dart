import 'dart:async';

import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';

import '../models/visit_model.dart';
import '../repositories/visit_repository.dart';
import '../services/sync_service.dart';

class VisitProvider extends ChangeNotifier with WidgetsBindingObserver {
  final VisitRepository repository;
  final SyncService syncService;
  final Connectivity connectivity;

  VisitProvider({
    required this.repository,
    required this.syncService,
    required this.connectivity,
  });

  // --------------------------------------------------
  // STATE VARIABLES
  // --------------------------------------------------

  List<Visit> _visits = [];

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSyncing = false;
  bool _isOnline = false;
  bool _isDisposed = false;
  bool _isInitialized = false;
  bool _isForeground = true;

  bool _syncRequested = false;
  bool _forceSyncRequested = false;

  String? _error;

  int _loadVersion = 0;

  Future<void>? _activeSync;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  Timer? _retryTimer;

  final Uuid _uuid = const Uuid();

  // --------------------------------------------------
  // GETTERS
  // --------------------------------------------------

  List<Visit> get visits => List.unmodifiable(_visits);

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get isSyncing => _isSyncing;

  bool get isOnline => _isOnline;

  String? get error => _error;

  int get totalVisits => _visits.length;

  int get syncedCount {
    return _visits
        .where((visit) => visit.syncStatus == SyncStatus.synced)
        .length;
  }

  int get pendingCount {
    return _visits
        .where((visit) => visit.syncStatus != SyncStatus.synced)
        .length;
  }

  int get failedCount {
    return _visits
        .where((visit) => visit.syncStatus == SyncStatus.failed)
        .length;
  }

  // --------------------------------------------------
  // SAFE NOTIFY LISTENERS
  // --------------------------------------------------

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // INITIALIZATION
  // --------------------------------------------------

  Future<void> initialize() async {
    if (_isInitialized || _isDisposed) {
      return;
    }

    _isInitialized = true;

    WidgetsBinding.instance.addObserver(this);

    _isLoading = true;
    _safeNotify();

    try {
      // Recover visits interrupted during previous sync.
      await repository.recoverInterruptedSyncs();

      // Load today's visits from SQLite.
      await _loadVisits();

      // Listen for network changes.
      _listenToConnectivity();

      // Check current network status.
      await _checkConnectivity();

      // Start automatic retry timer.
      _startRetryTimer();
    } catch (e) {
      _error = 'Unable to initialize visits.';

      debugPrint('Initialization error: $e');
    } finally {
      _isLoading = false;
      _safeNotify();
    }

    // Automatically sync existing pending visits.
    if (!_isDisposed) {
      unawaited(syncNow());
    }
  }

  // --------------------------------------------------
  // LOAD VISITS FROM SQLITE
  // --------------------------------------------------

  Future<void> _loadVisits() async {
    if (_isDisposed) {
      return;
    }

    final currentVersion = ++_loadVersion;

    try {
      final result = await repository.getTodayVisits();

      if (_isDisposed || currentVersion != _loadVersion) {
        return;
      }

      _visits = result;

      _safeNotify();
    } catch (e) {
      if (_isDisposed || currentVersion != _loadVersion) {
        return;
      }

      _error = 'Unable to load visits.';

      debugPrint('Load visits error: $e');

      _safeNotify();
    }
  }

  // --------------------------------------------------
  // CHECK NETWORK CONNECTIVITY
  // --------------------------------------------------

  Future<bool> _checkConnectivity() async {
    if (_isDisposed) {
      return false;
    }

    try {
      final results = await connectivity.checkConnectivity();

      if (_isDisposed) {
        return false;
      }

      final connected = results.any(
        (result) => result != ConnectivityResult.none,
      );

      if (_isOnline != connected) {
        _isOnline = connected;
        _safeNotify();
      }

      return connected;
    } catch (e) {
      debugPrint('Connectivity check error: $e');

      _isOnline = false;

      _safeNotify();

      return false;
    }
  }

  // --------------------------------------------------
  // CONNECTIVITY LISTENER
  // --------------------------------------------------

  void _listenToConnectivity() {
    if (_isDisposed || _connectivitySubscription != null) {
      return;
    }

    _connectivitySubscription = connectivity.onConnectivityChanged.listen(
      (results) {
        if (_isDisposed) {
          return;
        }

        final connected = results.any(
          (result) => result != ConnectivityResult.none,
        );

        final wasOnline = _isOnline;

        _isOnline = connected;

        _safeNotify();

        // Automatically sync when internet reconnects.
        if (connected && !wasOnline && _isForeground) {
          unawaited(syncNow());
        }
      },
      onError: (Object error) {
        debugPrint('Connectivity listener error: $error');
      },
    );
  }

  // --------------------------------------------------
  // ADD NEW VISIT
  // --------------------------------------------------

  Future<bool> addVisit({
    required String shopName,
    required VisitOutcome outcome,
    required String note,
  }) async {
    if (_isSaving || _isDisposed) {
      return false;
    }

    if (shopName.trim().isEmpty) {
      _error = 'Please enter the shop name.';
      _safeNotify();

      return false;
    }

    _isSaving = true;
    _error = null;

    _safeNotify();

    try {
      final visit = Visit(
        id: _uuid.v4(),
        shopName: shopName.trim(),
        outcome: outcome,
        note: note.trim(),
        createdAt: DateTime.now(),
        syncStatus: SyncStatus.pending,
        retryCount: 0,
      );

      // STEP 1:
      // Always save locally first.
      await repository.insertVisit(visit);

      // STEP 2:
      // Invalidate older in-flight database queries.
      _loadVersion++;

      // STEP 3:
      // Immediately update the dashboard.
      if (!_isDisposed) {
        _visits = [visit, ..._visits.where((item) => item.id != visit.id)];

        _safeNotify();
      }

      // STEP 4:
      // Automatically request server synchronization.
      //
      // No manual refresh.
      // No sync button click.
      // No waiting for retry timer.
      //
      // If another sync is already running,
      // this visit will be processed in the next pass.
      if (!_isDisposed) {
        unawaited(syncNow());
      }

      return true;
    } catch (e) {
      _error = 'Unable to save visit. Please try again.';

      debugPrint('Add visit error: $e');

      _safeNotify();

      return false;
    } finally {
      _isSaving = false;

      _safeNotify();
    }
  }

  // --------------------------------------------------
  // AUTOMATIC AND MANUAL SYNC ENTRY POINT
  // --------------------------------------------------

  Future<void> syncNow({bool force = false}) {
    if (_isDisposed) {
      return Future<void>.value();
    }

    // Register a new sync request.
    _syncRequested = true;

    if (force) {
      _forceSyncRequested = true;
    }

    // If a sync is already running, do not discard
    // the new request. The current worker will
    // process it in the next iteration.
    final runningSync = _activeSync;

    if (runningSync != null) {
      return runningSync;
    }

    final completer = Completer<void>();

    // Register the active operation before starting.
    _activeSync = completer.future;

    unawaited(_runSyncQueue(completer));

    return completer.future;
  }

  // --------------------------------------------------
  // PROCESS SYNC REQUESTS
  // --------------------------------------------------

  Future<void> _runSyncQueue(Completer<void> completer) async {
    try {
      while (_syncRequested && !_isDisposed && _isForeground) {
        _syncRequested = false;

        final force = _forceSyncRequested;

        _forceSyncRequested = false;

        // Always check actual current connectivity
        // instead of depending on an old cached value.
        final connected = await _checkConnectivity();

        if (_isDisposed) {
          break;
        }

        if (!connected) {
          // Visits remain safely stored in SQLite.
          // Reconnection listener will retry later.
          break;
        }

        _isSyncing = true;
        _error = null;

        _safeNotify();

        try {
          // Upload all eligible pending visits.
          await syncService.syncPendingVisits(
            force: force,
            onChanged: () async {
              await _loadVisits();
            },
          );
        } catch (e) {
          _error = 'Synchronization failed. Will retry automatically.';

          debugPrint('Sync error: $e');

          _safeNotify();
        }

        // Ensure the dashboard displays the latest
        // persisted sync status.
        await _loadVisits();

        // If another visit was added while syncing,
        // _syncRequested becomes true and this loop
        // processes that visit automatically.
      }
    } catch (e) {
      debugPrint('Sync queue error: $e');

      _error = 'Unable to complete synchronization.';
    } finally {
      _isSyncing = false;
      _activeSync = null;

      if (!completer.isCompleted) {
        completer.complete();
      }

      _safeNotify();

      // Handle any request received during cleanup.
      if (_syncRequested && !_isDisposed && _isForeground) {
        unawaited(syncNow());
      }
    }
  }

  // --------------------------------------------------
  // AUTOMATIC RETRY TIMER
  // --------------------------------------------------

  void _startRetryTimer() {
    _retryTimer?.cancel();

    if (_isDisposed || !_isForeground) {
      return;
    }

    _retryTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_isDisposed || !_isForeground || _activeSync != null) {
        return;
      }

      // The repository decides which visits are
      // eligible based on their retry/backoff time.
      unawaited(syncNow());
    });
  }

  // --------------------------------------------------
  // PULL TO REFRESH
  // --------------------------------------------------

  Future<void> refresh() async {
    if (_isDisposed) {
      return;
    }

    _error = null;

    await _loadVisits();

    await syncNow();
  }

  // --------------------------------------------------
  // CLEAR ERROR
  // --------------------------------------------------

  void clearError() {
    _error = null;

    _safeNotify();
  }

  // --------------------------------------------------
  // APPLICATION LIFECYCLE
  // --------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) {
      return;
    }

    if (state == AppLifecycleState.resumed) {
      _isForeground = true;

      _startRetryTimer();

      // Refresh and synchronize when app resumes.
      unawaited(refresh());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _isForeground = false;

      _retryTimer?.cancel();
    }
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    _isDisposed = true;

    WidgetsBinding.instance.removeObserver(this);

    _retryTimer?.cancel();

    _connectivitySubscription?.cancel();

    super.dispose();
  }
}


/*import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/visit_model.dart';
import '../repositories/visit_repository.dart';
import '../services/sync_service.dart';

class VisitProvider extends ChangeNotifier with WidgetsBindingObserver {
  final VisitRepository repository;
  final SyncService syncService;
  final Connectivity connectivity;

  VisitProvider({
    required this.repository,
    required this.syncService,
    required this.connectivity,
  });

  List<Visit> _visits = [];

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isOnline = false;
  bool _isSyncing = false;
  bool _disposed = false;
  bool _initialized = false;
  bool _foreground = true;

  int _loadVersion = 0;

  String? _error;

  Timer? _retryTimer;

  StreamSubscription<List<ConnectivityResult>>? _networkSubscription;

  List<Visit> get visits => List.unmodifiable(_visits);

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;

  String? get error => _error;

  int get totalVisits => _visits.length;

  int get syncedCount =>
      _visits.where((visit) => visit.syncStatus == SyncStatus.synced).length;

  int get pendingCount =>
      _visits.where((visit) => visit.syncStatus != SyncStatus.synced).length;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<void> initialize() async {
    if (_initialized || _disposed) return;

    _initialized = true;

    WidgetsBinding.instance.addObserver(this);

    try {
      await repository.recoverInterruptedSyncs();

      await loadVisits();

      final results = await connectivity.checkConnectivity();

      _isOnline = _hasConnection(results);
    } catch (_) {
      _error = 'Unable to initialize workspace.';
    } finally {
      _isLoading = false;
      _notify();
    }

    if (_disposed) return;

    _networkSubscription = connectivity.onConnectivityChanged.listen(
      (results) {
        final wasOnline = _isOnline;

        _isOnline = _hasConnection(results);

        _notify();

        if (_isOnline && !wasOnline && _foreground) {
          unawaited(syncNow());
        }
      },

      onError: (Object error) {
        _error = 'Network monitoring interrupted.';
        _notify();
      },
    );

    if (_foreground) {
      _startRetryTimer();

      if (_isOnline) {
        unawaited(syncNow());
      }
    }
  }

  Future<void> loadVisits() async {
    final version = ++_loadVersion;

    final result = await repository.getTodayVisits();

    if (_disposed || version != _loadVersion) {
      return;
    }

    _visits = result;

    _notify();
  }

  Future<void> refresh() async {
    try {
      _error = null;

      final results = await connectivity.checkConnectivity();

      _isOnline = _hasConnection(results);

      await loadVisits();

      if (_isOnline) {
        await syncNow();
      }
    } catch (_) {
      _error = 'Unable to refresh visits.';
    } finally {
      _notify();
    }
  }

  Future<void> addVisit({
    required String shopName,
    required VisitOutcome outcome,
    required String note,
  }) async {
    if (_isSaving) {
      throw StateError('A visit is already being saved.');
    }

    if (shopName.trim().isEmpty) {
      throw ArgumentError('Shop name is required.');
    }

    _isSaving = true;

    _notify();

    try {
      final visit = Visit(
        id: const Uuid().v4(),
        shopName: shopName.trim(),
        outcome: outcome,
        note: note.trim(),
        createdAt: DateTime.now(),
      );

      // Save locally first.
      await repository.insertVisit(visit);

      // Invalidate any older in-flight list query.
      _loadVersion++;

      _visits = [visit, ..._visits.where((item) => item.id != visit.id)];

      _notify();

      // The visit is already durable.
      // A refresh failure must not report a save failure.
      try {
        await loadVisits();
      } catch (_) {
        _error = 'Visit saved. Unable to refresh list.';
      }
    } finally {
      _isSaving = false;
      _notify();
    }

    if (_isOnline && !_disposed && _foreground) {
      unawaited(syncNow());
    }
  }

  Future<void> syncNow({bool force = false}) async {
    if (_disposed || _isSyncing || !_isOnline || !_foreground) {
      return;
    }

    _isSyncing = true;
    _error = null;

    _notify();

    try {
      await syncService.syncPendingVisits(
        force: force,

        onChanged: () async {
          if (!_disposed) {
            await loadVisits();
          }
        },
      );
    } catch (_) {
      _error = 'Synchronization interrupted. Please retry.';
    } finally {
      _isSyncing = false;

      _notify();
    }
  }

  void _startRetryTimer() {
    _retryTimer?.cancel();

    _retryTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (_disposed || !_foreground) return;

      try {
        final results = await connectivity.checkConnectivity();

        if (_disposed || !_foreground) return;

        _isOnline = _hasConnection(results);

        await loadVisits();

        if (_isOnline) {
          await syncNow();
        }
      } catch (_) {
        _error = 'Unable to refresh workspace.';
        _notify();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _foreground = true;

      _startRetryTimer();

      unawaited(refresh());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      _foreground = false;

      _retryTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    WidgetsBinding.instance.removeObserver(this);

    _retryTimer?.cancel();

    _networkSubscription?.cancel();

    super.dispose();
  }
}
*/