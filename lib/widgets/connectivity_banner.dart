import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class ConnectivityBanner extends StatelessWidget {
  final bool isOnline;
  final bool isSyncing;

  const ConnectivityBanner({
    super.key,
    required this.isOnline,
    required this.isSyncing,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? AppColors.secondary : AppColors.warning;

    final background = isOnline ? AppColors.mint : AppColors.warningLight;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: color.withOpacity(0.12)),
      ),

      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,

            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(
              isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
              color: color,
              size: 23,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  !isOnline
                      ? "You're working offline"
                      : isSyncing
                      ? 'Synchronizing your visits'
                      : 'Network available',

                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  !isOnline
                      ? 'Your visits are safe on this device.'
                      : isSyncing
                      ? 'You can continue logging visits.'
                      : 'Saved visits will sync automatically.',

                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          if (isSyncing && isOnline)
            SizedBox(
              width: 17,
              height: 17,

              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            ),
        ],
      ),
    );
  }
}

class NetworkChip extends StatelessWidget {
  final bool isOnline;

  const NetworkChip({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? AppColors.secondary : AppColors.warning;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),

      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),

      decoration: BoxDecoration(
        color: isOnline ? AppColors.mint : AppColors.warningLight,

        borderRadius: BorderRadius.circular(30),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Container(
            width: 7,
            height: 7,

            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),

          const SizedBox(width: 6),

          Text(
            isOnline ? 'Online' : 'Offline',

            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
