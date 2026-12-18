import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/visit_model.dart';

class OutcomeCard extends StatelessWidget {
  final VisitOutcome outcome;
  final bool selected;
  final VoidCallback onTap;

  const OutcomeCard({
    super.key,
    required this.outcome,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, color, background, description) = switch (outcome) {
      VisitOutcome.successful => (
        Icons.check_circle_outline_rounded,
        AppColors.success,
        AppColors.successLight,
        'Visit completed',
      ),

      VisitOutcome.followUp => (
        Icons.event_repeat_rounded,
        AppColors.warning,
        AppColors.warningLight,
        'Another visit needed',
      ),

      VisitOutcome.shopClosed => (
        Icons.lock_outline_rounded,
        AppColors.blue,
        AppColors.blueLight,
        'Unable to meet',
      ),

      VisitOutcome.notInterested => (
        Icons.remove_circle_outline_rounded,
        AppColors.error,
        AppColors.errorLight,
        'Declined the offer',
      ),
    };

    return Semantics(
      button: true,
      selected: selected,

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),

          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,

            padding: const EdgeInsets.all(13),

            decoration: BoxDecoration(
              color: selected ? background : Colors.white,

              borderRadius: BorderRadius.circular(19),

              border: Border.all(
                color: selected ? color : AppColors.border,

                width: selected ? 1.7 : 1,
              ),

              boxShadow: [
                if (selected)
                  BoxShadow(
                    color: color.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    Container(
                      width: 39,
                      height: 39,

                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withOpacity(0.75)
                            : background,

                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Icon(icon, size: 22, color: color),
                    ),

                    const Spacer(),

                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,

                      color: selected ? color : AppColors.border,

                      size: 19,
                    ),
                  ],
                ),

                const SizedBox(height: 11),

                Text(
                  outcome.label,

                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,

                    color: selected ? color : AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  description,

                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
