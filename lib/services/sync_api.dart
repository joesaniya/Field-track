import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../models/visit_model.dart';

abstract class SyncApi {
  Future<void> uploadVisit(Visit visit);
}

class LocalStubSyncApi implements SyncApi {
  final AppDatabase appDatabase;

  final Future<bool> Function() isOnline;

  final bool simulateFirstFailure;

  final Set<String> _attemptedVisits = {};

  LocalStubSyncApi({
    required this.appDatabase,
    required this.isOnline,
    this.simulateFirstFailure = true,
  });

  @override
  Future<void> uploadVisit(Visit visit) async {
    if (!await isOnline()) {
      throw Exception('No network connection');
    }

    await Future.delayed(const Duration(milliseconds: 900));

    if (!await isOnline()) {
      throw Exception('Connection lost during sync');
    }

    if (simulateFirstFailure &&
        visit.retryCount == 0 &&
        _attemptedVisits.add(visit.id)) {
      throw Exception('503: Temporary server unavailable');
    }

    final db = await appDatabase.database;

    await db.insert('remote_visits', {
      'id': visit.id,
      'payload': jsonEncode(visit.toApiJson()),
      'received_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
}
