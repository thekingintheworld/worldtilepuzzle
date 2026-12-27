import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The top bar of the inner screens: round back button, title, and
/// something on the right (M13, M15, M16).
class BackTopBar extends StatelessWidget {
  const BackTopBar({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.backTooltip = 'Back',
  });

  final String title;

  /// Gold icon before the title (the trophy on Leaderboard).
  final IconData? icon;
  final Widget? trailing;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          Material(
            color: AppColors.surfaceContainerLowest,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.outlineVariant),
            ),
            child: IconButton(
              tooltip: backTooltip,
              onPressed: Get.back,
              icon: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (icon != null) ...[
            Icon(icon, color: AppColors.accent, size: 26),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              title,
              style: AppText.headlineMd.copyWith(color: AppColors.onSurface),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
