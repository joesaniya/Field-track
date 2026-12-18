import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_illustrations.dart';

class DashboardBanner extends StatelessWidget {
  const DashboardBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(26),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),

      child: Stack(
        children: [
          Positioned(
            right: -45,
            top: -65,

            child: Container(
              width: 210,
              height: 210,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                border: Border.all(
                  color: Colors.white.withOpacity(0.07),
                  width: 25,
                ),
              ),
            ),
          ),

          Positioned(
            bottom: -85,
            right: 50,

            child: Container(
              width: 180,
              height: 180,

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withOpacity(0.05),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 12, 22),

            child: LayoutBuilder(
              builder: (context, constraints) {
                final illustrationSize = constraints.maxWidth < 290
                    ? 95.0
                    : 125.0;

                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          const Text(
                            'YOUR FIELD COMPANION',

                            style: TextStyle(
                              color: AppColors.gold,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'Go further.\nStay connected.',

                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              height: 1.18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            'Every visit matters. Your work '
                            'is always with you.',

                            style: TextStyle(
                              color: Color(0xFFCFDCF3),
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 15),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.10),

                              borderRadius: BorderRadius.circular(30),

                              border: Border.all(
                                color: AppColors.gold.withOpacity(0.30),
                              ),
                            ),

                            child: const Row(
                              mainAxisSize: MainAxisSize.min,

                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  color: AppColors.gold,
                                  size: 13,
                                ),

                                SizedBox(width: 5),

                                Flexible(
                                  child: Text(
                                    'Offline ready',

                                    style: TextStyle(
                                      color: AppColors.goldLight,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 4),

                    AppIllustration(
                      type: IllustrationType.shop,
                      size: illustrationSize,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
