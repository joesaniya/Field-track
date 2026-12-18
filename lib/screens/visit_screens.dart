import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../models/visit_model.dart';
import '../providers/visit_provider.dart';

import '../widgets/dashboard_banner.dart';
import '../widgets/statistics_card.dart';
import '../widgets/connectivity_banner.dart';
import '../widgets/visit_card.dart';
import '../widgets/empty_state.dart';

import 'add_visit_screen.dart';

enum VisitFilter { all, synced, pending }

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key});

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  VisitFilter _selectedFilter = VisitFilter.all;

  void _openAddVisit() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddVisitScreen()));
  }

  List<Visit> _filterVisits(List<Visit> visits) {
    switch (_selectedFilter) {
      case VisitFilter.all:
        return visits;

      case VisitFilter.synced:
        return visits
            .where((visit) => visit.syncStatus == SyncStatus.synced)
            .toList();

      case VisitFilter.pending:
        return visits
            .where((visit) => visit.syncStatus != SyncStatus.synced)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VisitProvider>();

    final filteredVisits = _filterVisits(provider.visits);

    return Scaffold(
      appBar: _buildAppBar(provider),

      body: SafeArea(
        bottom: false,

        child: provider.isLoading
            ? _loadingState()
            : RefreshIndicator(
                color: AppColors.secondary,
                onRefresh: provider.refresh,

                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),

                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),

                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            _buildHeading(),

                            const SizedBox(height: 23),

                            const DashboardBanner(),

                            const SizedBox(height: 25),

                            _sectionHeading(
                              'Daily overview',
                              'Your activity at a glance',
                            ),

                            const SizedBox(height: 14),

                            _buildStatistics(provider),

                            const SizedBox(height: 14),

                            SyncProgressCard(
                              total: provider.totalVisits,
                              synced: provider.syncedCount,
                            ),

                            const SizedBox(height: 16),

                            ConnectivityBanner(
                              isOnline: provider.isOnline,
                              isSyncing: provider.isSyncing,
                            ),

                            if (provider.error != null) ...[
                              const SizedBox(height: 12),

                              _errorBanner(provider.error!, provider.refresh),
                            ],

                            const SizedBox(height: 28),

                            _buildHistoryHeading(provider),

                            const SizedBox(height: 14),

                            _buildFilters(provider),

                            const SizedBox(height: 18),
                          ],
                        ),
                      ),
                    ),

                    if (filteredVisits.isEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),

                        sliver: SliverToBoxAdapter(
                          child: EmptyState(
                            hasVisits: provider.visits.isNotEmpty,

                            onAddVisit: _openAddVisit,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),

                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final visit = filteredVisits[index];

                            return VisitCard(
                              key: ValueKey(visit.id),
                              visit: visit,
                            );
                          }, childCount: filteredVisits.length),
                        ),
                      ),

                    const SliverToBoxAdapter(child: SizedBox(height: 25)),
                  ],
                ),
              ),
      ),

      bottomNavigationBar: _buildBottomBar(),
    );
  }

  PreferredSizeWidget _buildAppBar(VisitProvider provider) {
    return AppBar(
      toolbarHeight: 72,

      title: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),

            child: const Icon(
              Icons.explore_rounded,
              color: AppColors.gold,
              size: 26,
            ),
          ),

          const SizedBox(width: 10),

          const Flexible(
            child: Text.rich(
              TextSpan(
                text: 'FieldTrack',

                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                  color: AppColors.textPrimary,
                ),

                children: [
                  TextSpan(
                    text: '.',

                    style: TextStyle(color: AppColors.gold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      actions: [
        NetworkChip(isOnline: provider.isOnline),

        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 13,
              color: AppColors.secondary,
            ),

            const SizedBox(width: 7),

            Flexible(
              child: Text(
                DateFormat(
                  'EEEE, dd MMMM',
                ).format(DateTime.now()).toUpperCase(),

                style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 9),

        Text(
          "Today's visits",
          style: Theme.of(context).textTheme.headlineLarge,
        ),

        const SizedBox(height: 5),

        const Text(
          'Your day, organized and connected.',

          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),

        const SizedBox(height: 4),

        Text(
          subtitle,

          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatistics(VisitProvider provider) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Expanded(
          child: StatisticsCard(
            label: 'Total visits',
            value: provider.totalVisits,
            icon: Icons.assignment_outlined,
            color: AppColors.secondary,
            background: AppColors.mint,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: StatisticsCard(
            label: 'Synced',
            value: provider.syncedCount,
            icon: Icons.cloud_done_outlined,
            color: AppColors.success,
            background: AppColors.successLight,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: StatisticsCard(
            label: 'To sync',
            value: provider.pendingCount,
            icon: Icons.schedule_rounded,
            color: AppColors.warning,
            background: AppColors.warningLight,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryHeading(VisitProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _sectionHeading(
            'Visit history',
            '${provider.totalVisits} visits recorded today',
          ),
        ),

        const SizedBox(width: 8),

        OutlinedButton.icon(
          onPressed: !provider.isOnline || provider.isSyncing
              ? null
              : () => provider.syncNow(force: true),

          icon: provider.isSyncing
              ? const SizedBox(
                  width: 15,
                  height: 15,

                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.sync_rounded, size: 18),

          label: Text(
            provider.isSyncing ? 'Syncing' : 'Sync now',

            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),

          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.secondary,
            backgroundColor: Colors.white,

            side: const BorderSide(color: AppColors.border),

            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(VisitProvider provider) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,

      children: [
        _filterChip(
          VisitFilter.all,
          'All visits',
          provider.totalVisits,
          Icons.grid_view_rounded,
        ),

        _filterChip(
          VisitFilter.synced,
          'Synced',
          provider.syncedCount,
          Icons.cloud_done_outlined,
        ),

        _filterChip(
          VisitFilter.pending,
          'To sync',
          provider.pendingCount,
          Icons.schedule_rounded,
        ),
      ],
    );
  }

  Widget _filterChip(
    VisitFilter filter,
    String label,
    int count,
    IconData icon,
  ) {
    final selected = _selectedFilter == filter;

    return ChoiceChip(
      selected: selected,
      showCheckmark: false,

      backgroundColor: Colors.white,
      selectedColor: AppColors.primary,

      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),

      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),

      label: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(
            icon,
            size: 14,

            color: selected ? AppColors.gold : AppColors.secondary,
          ),

          const SizedBox(width: 5),

          Text(
            label,

            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,

              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),

          const SizedBox(width: 6),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),

            decoration: BoxDecoration(
              color: selected ? Colors.white.withOpacity(0.15) : AppColors.mint,

              borderRadius: BorderRadius.circular(20),
            ),

            child: Text(
              '$count',

              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,

                color: selected ? Colors.white : AppColors.primary,
              ),
            ),
          ),
        ],
      ),

      onSelected: (_) {
        setState(() {
          _selectedFilter = filter;
        });
      },
    );
  }

  Widget _errorBanner(String message, Future<void> Function() onRetry) {
    return Container(
      padding: const EdgeInsets.all(13),

      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,

              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),

          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _loadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          CircularProgressIndicator(color: AppColors.secondary),

          SizedBox(height: 16),

          Text('Preparing your workspace...'),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        border: const Border(top: BorderSide(color: AppColors.border)),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),

      child: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 13, 20, 13),

          child: Container(
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient,
              borderRadius: BorderRadius.circular(18),
            ),

            child: Material(
              color: Colors.transparent,

              child: InkWell(
                onTap: _openAddVisit,

                borderRadius: BorderRadius.circular(18),

                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 19, vertical: 17),

                  child: Row(
                    children: [
                      Icon(
                        Icons.add_circle_outline_rounded,
                        color: AppColors.gold,
                        size: 24,
                      ),

                      SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          'Log a new visit',

                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),

                      Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
