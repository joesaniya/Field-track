import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shop_app/widgets/app_illustrations.dart';
import 'package:shop_app/widgets/dashboard_banner.dart';
import 'package:shop_app/widgets/sync_status_badge.dart';
import 'package:shop_app/models/visit_model.dart';
import 'package:shop_app/core/theme/app_theme.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  group('FieldTrack Widget Tests', () {
    testWidgets('Dashboard banner renders correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(const DashboardBanner()));

      expect(find.text('Go further.\nStay connected.'), findsOneWidget);

      expect(find.text('Offline ready'), findsOneWidget);

      expect(find.byType(AppIllustration), findsOneWidget);
    });

    testWidgets('Pending sync status is displayed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(const SyncStatusBadge(status: SyncStatus.pending)),
      );

      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('Synced status is displayed', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const SyncStatusBadge(status: SyncStatus.synced)),
      );

      expect(find.text('Synced'), findsOneWidget);
    });

    testWidgets('Failed sync status is displayed', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const SyncStatusBadge(status: SyncStatus.failed)),
      );

      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('Syncing status displays loading indicator', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(const SyncStatusBadge(status: SyncStatus.syncing)),
      );

      expect(find.text('Syncing'), findsOneWidget);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('All custom illustrations render without errors', (
      WidgetTester tester,
    ) async {
      for (final type in IllustrationType.values) {
        await tester.pumpWidget(buildTestWidget(AppIllustration(type: type)));

        expect(find.byType(AppIllustration), findsOneWidget);

        expect(tester.takeException(), isNull);
      }
    });
  });
}
