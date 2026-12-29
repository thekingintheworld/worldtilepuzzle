import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/back_top_bar.dart';
import '../../../widgets/cards.dart';
import '../controllers/settings_controller.dart';

/// M15 Settings.
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = c.settings;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const BackTopBar(title: 'Settings'),
            Expanded(
              child: Obx(
                () => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    _Section('Language', [
                      _Item(
                        icon: Icons.translate,
                        title: 'App language',
                        trailing: _LanguageSwitch(
                          value: s.language.value,
                          onChanged: c.setLanguage,
                        ),
                      ),
                    ]),
                    _Section('Sound & Vibration', [
                      _SwitchItem(Icons.music_note, 'Music', s.music),
                      _SwitchItem(
                        Icons.volume_up,
                        'Sound effects',
                        s.soundEffects,
                      ),
                      _SwitchItem(Icons.vibration, 'Vibration', s.vibration),
                    ]),
                    _Section('Readability', [
                      _SwitchItem(
                        Icons.format_size,
                        'Large Khmer text',
                        s.largeKhmerText,
                      ),
                      _SwitchItem(
                        Icons.contrast,
                        'High contrast',
                        s.highContrast,
                      ),
                    ]),
                    _Section('Account', [
                      _Item(
                        title: c.player?.name ?? 'Guest',
                        subtitle:
                            c.player?.contact ??
                            'Progress saved on this phone only',
                        trailing: c.isGuest
                            ? const Pill(text: 'Not signed in')
                            : const Pill.gold(text: 'Signed in'),
                      ),
                      c.isGuest
                          ? _Item(
                              icon: Icons.login,
                              title: 'Log in',
                              color: AppColors.primary,
                              chevron: true,
                              onTap: c.logIn,
                            )
                          : _Item(
                              icon: Icons.logout,
                              title: 'Log out',
                              color: AppColors.error,
                              chevron: true,
                              onTap: c.logOut,
                            ),
                    ]),
                    _Section('Help & Info', [
                      _Item(
                        icon: Icons.help,
                        title: 'How to Play',
                        chevron: true,
                        onTap: c.openHowToPlay,
                      ),
                      _Item(
                        icon: Icons.info,
                        title: 'About',
                        trailing: Text(
                          'Version ${SettingsController.version}',
                          style: AppText.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "LANGUAGE" + a card with rows.
class _Section extends StatelessWidget {
  const _Section(this.title, this.items);

  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            title.toUpperCase(),
            style: AppText.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: Color(0x99D4C5AE)),
                  items[i],
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.color,
    this.chevron = false,
    this.onTap,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Text and icon color (red for Log out). Default: normal text.
  final Color? color;
  final bool chevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? AppColors.onSurface;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: color ?? AppColors.primary),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: (color == null ? AppText.titleMd : AppText.labelLg)
                        .copyWith(color: textColor),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppText.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: AppText.tabular,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
            if (chevron)
              Icon(
                Icons.chevron_right,
                color: color ?? AppColors.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

class _SwitchItem extends StatelessWidget {
  const _SwitchItem(this.icon, this.title, this.value);

  final IconData icon;
  final String title;
  final RxBool value;

  @override
  Widget build(BuildContext context) => Obx(
    () => _Item(
      icon: icon,
      title: title,
      onTap: value.toggle,
      trailing: Switch(
        value: value.value,
        onChanged: (v) => value.value = v,
        activeThumbColor: AppColors.surfaceContainerLowest,
        activeTrackColor: AppColors.primary,
        inactiveThumbColor: AppColors.surfaceContainerLowest,
        inactiveTrackColor: AppColors.outline.withValues(alpha: 0.4),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
  );
}

/// English | ខ្មែរ
class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (code, label) in const [('en', 'English'), ('km', 'ខ្មែរ')])
          GestureDetector(
            onTap: () => onChanged(code),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: value == code ? AppColors.primary : null,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label,
                style: AppText.labelSm.copyWith(
                  color: value == code
                      ? AppColors.onPrimary
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
