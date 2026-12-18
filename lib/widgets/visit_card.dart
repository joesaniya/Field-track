import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../models/visit_model.dart';
import 'sync_status_badge.dart';

class VisitCard extends StatelessWidget {
  final Visit visit;

  const VisitCard({super.key, required this.visit});

  @override
  Widget build(BuildContext context) {
    final (icon, color, background) = switch (visit.outcome) {
      VisitOutcome.successful => (
        Icons.check_circle_outline_rounded,
        AppColors.success,
        AppColors.successLight,
      ),

      VisitOutcome.followUp => (
        Icons.event_repeat_rounded,
        AppColors.warning,
        AppColors.warningLight,
      ),

      VisitOutcome.shopClosed => (
        Icons.lock_outline_rounded,
        AppColors.blue,
        AppColors.blueLight,
      ),

      VisitOutcome.notInterested => (
        Icons.remove_circle_outline_rounded,
        AppColors.error,
        AppColors.errorLight,
      ),
    };

    final shortId = visit.id.length >= 4
        ? visit.id.substring(0, 4).toUpperCase()
        : visit.id.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),

        border: Border.all(color: AppColors.border),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Container(
                width: 49,
                height: 49,

                decoration: BoxDecoration(
                  gradient: AppColors.lightGradient,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: const Icon(
                  Icons.storefront_rounded,
                  size: 26,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      visit.shopName,

                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),

                        const SizedBox(width: 5),

                        Flexible(
                          child: Text(
                            DateFormat('hh:mm a').format(visit.createdAt),

                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 7),

              SyncStatusBadge(status: visit.syncStatus),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),

            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(30),
            ),

            child: Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(icon, size: 14, color: color),

                const SizedBox(width: 6),

                Text(
                  visit.outcome.label,

                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),

          if (visit.note.isNotEmpty) ...[
            const SizedBox(height: 13),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),

              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(13),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'VISIT NOTE',

                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    visit.note,

                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (visit.syncStatus == SyncStatus.failed) ...[
            const SizedBox(height: 13),

            Container(
              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(11),
              ),

              child: Row(
                children: [
                  const Icon(
                    Icons.refresh_rounded,
                    size: 17,
                    color: AppColors.error,
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Text(
                      'Retry scheduled · Attempt '
                      '${visit.retryCount}',

                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 13),

          const Divider(height: 1),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.secondary,
                size: 15,
              ),

              const SizedBox(width: 6),

              const Expanded(
                child: Text(
                  'Saved on this device',

                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              Text(
                'Visit #$shortId',

                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
