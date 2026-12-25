import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_pages.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum NavTab { home, levels, vocabulary, profile }

/// The bottom navigation from the designs (Home · Levels · Vocabulary ·
/// Profile). Put it in `Scaffold.bottomNavigationBar` of each tab screen.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.current});

  final NavTab current;

  static const _items = [
    (NavTab.home, 'Home', Icons.home_outlined, Icons.home, Routes.home),
    (
      NavTab.levels,
      'Levels',
      Icons.grid_view_outlined,
      Icons.grid_view_rounded,
      Routes.levels,
    ),
    (
      NavTab.vocabulary,
      'Vocabulary',
      Icons.menu_book_outlined,
      Icons.menu_book,
      Routes.vocabulary,
    ),
    (
      NavTab.profile,
      'Profile',
      Icons.person_outline,
      Icons.person,
      Routes.profile,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              for (final (tab, label, icon, activeIcon, route) in _items)
                Expanded(
                  child: _NavItem(
                    label: label,
                    icon: tab == current ? activeIcon : icon,
                    active: tab == current,
                    onTap: tab == current ? null : () => Get.offNamed(route),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.onSurfaceVariant;
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(height: 4),
              Text(label, style: AppText.labelSm.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
