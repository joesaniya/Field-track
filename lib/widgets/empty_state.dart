import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_illustrations.dart';

class EmptyState extends StatelessWidget {
  final bool hasVisits;
  final VoidCallback onAddVisit;

  const EmptyState({
    super.key,
    required this.hasVisits,
    required this.onAddVisit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 28),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        children: [
          const AppIllustration(type: IllustrationType.empty, size: 150),

          const SizedBox(height: 18),

          Text(
            hasVisits ? 'No matching visits' : 'A fresh start awaits!',

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            hasVisits
                ? 'Try another filter to view your visits.'
                : 'Log your first shop visit and keep '
                      'your field work organized, '
                      'wherever the day takes you.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 13,
              height: 1.7,
              color: AppColors.textSecondary,
            ),
          ),

          if (!hasVisits) ...[
            const SizedBox(height: 22),

            OutlinedButton.icon(
              onPressed: onAddVisit,

              icon: const Icon(Icons.add_circle_outline_rounded, size: 20),

              label: const Text('Log your first visit'),

              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                backgroundColor: AppColors.mint,

                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),

                side: const BorderSide(color: AppColors.mintDark),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
