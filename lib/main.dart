import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shop_app/screens/visit_screens.dart';

import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'repositories/visit_repository.dart';
import 'services/sync_api.dart';
import 'services/sync_service.dart';
import 'providers/visit_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  final appDatabase = AppDatabase.instance;

  final connectivity = Connectivity();

  final repository = SQLiteVisitRepository(appDatabase);

  Future<bool> isOnline() async {
    final results = await connectivity.checkConnectivity();

    return results.any((result) => result != ConnectivityResult.none);
  }

  final syncApi = LocalStubSyncApi(
    appDatabase: appDatabase,
    isOnline: isOnline,

    // Do not intentionally fail the first upload.
    simulateFirstFailure: false,
  );

  final syncService = SyncService(
    repository: repository,
    api: syncApi,
    isOnline: isOnline,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final provider = VisitProvider(
          repository: repository,
          syncService: syncService,
          connectivity: connectivity,
        );

        unawaited(provider.initialize());

        return provider;
      },
      child: const FieldTrackApp(),
    ),
  );
}

class FieldTrackApp extends StatelessWidget {
  const FieldTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FieldTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const VisitsScreen(),
    );
  }
}



/*import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shop_app/screens/visit_screens.dart';

import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';

import 'providers/visit_provider.dart';
import 'repositories/visit_repository.dart';

import 'services/sync_api.dart';
import 'services/sync_service.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final database = AppDatabase.instance;

  final repository = SQLiteVisitRepository(
    database,
  );

  final connectivity = Connectivity();

  Future<bool> isOnline() async {
    final results =
        await connectivity.checkConnectivity();

    return results.any(
      (result) =>
          result != ConnectivityResult.none,
    );
  }

  final api = LocalStubSyncApi(
    appDatabase: database,
    isOnline: isOnline,

    simulateFirstFailure: true,
  );

  final syncService = SyncService(
    repository: repository,
    api: api,
    isOnline: isOnline,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final provider = VisitProvider(
          repository: repository,
          syncService: syncService,
          connectivity: connectivity,
        );

        unawaited(provider.initialize());

        return provider;
      },

      child: const FieldTrackApp(),
    ),
  );
}

class FieldTrackApp extends StatelessWidget {
  const FieldTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FieldTrack',

      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      home: const VisitsScreen(),
    );
  }
}*/