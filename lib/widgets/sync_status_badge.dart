import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/visit_model.dart';

class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;

  const SyncStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, icon, color, background) = switch (status) {
      SyncStatus.synced => (
        'Synced',
        Icons.cloud_done_outlined,
        AppColors.success,
        AppColors.successLight,
      ),

      SyncStatus.pending => (
        'Pending',
        Icons.schedule_rounded,
        AppColors.warning,
        AppColors.warningLight,
      ),

      SyncStatus.syncing => (
        'Syncing',
        Icons.sync_rounded,
        AppColors.blue,
        AppColors.blueLight,
      ),

      SyncStatus.failed => (
        'Failed',
        Icons.error_outline_rounded,
        AppColors.error,
        AppColors.errorLight,
      ),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),

        border: Border.all(color: color.withOpacity(0.10)),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          if (status == SyncStatus.syncing)
            SizedBox(
              width: 12,
              height: 12,

              child: CircularProgressIndicator(strokeWidth: 1.7, color: color),
            )
          else
            Icon(icon, size: 14, color: color),

          const SizedBox(width: 5),

          Text(
            label,

            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
