import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'ornaments.dart';

const _gold60 = Color(0x99C9A227); // accent / 60%

/// The big ivory card with a 2px gold border and Kbach corners
/// (profile card, daily card, guest cards).
class GoldCard extends StatelessWidget {
  const GoldCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.cornerLeft = false,
    this.cornerRight = true,
    this.cornerColor = _gold60,
    this.raised = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool cornerLeft;
  final bool cornerRight;
  final Color cornerColor;

  /// Bigger shadow (shadow-md instead of shadow-sm).
  final bool raised;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accent, width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF3B2A1A,
            ).withValues(alpha: raised ? 0.1 : 0.06),
            offset: Offset(0, raised ? 4 : 1),
            blurRadius: raised ? 10 : 3,
          ),
        ],
      ),
      child: Stack(
        children: [
          if (cornerLeft)
            Positioned(
              top: 8,
              left: 8,
              child: KbachCorner(color: cornerColor, size: 32, simple: true),
            ),
          if (cornerRight)
            Positioned(
              top: 8,
              right: 8,
              child: KbachCorner(
                color: cornerColor,
                size: 32,
                simple: true,
                flipX: true,
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

/// Shown to guests on screens that need an account (M11 / M12 guest).
class GuestPromptCard extends StatelessWidget {
  const GuestPromptCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.buttons,
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return GoldCard(
      cornerLeft: true,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.goldSurface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent),
            ),
            child: Icon(icon, size: 34, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.headlineMd.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            buttons[i],
          ],
        ],
      ),
    );
  }
}

/// Small rounded label, e.g. "Current", "Needs 30 ★", "35%".
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.text,
    this.background = AppColors.surfaceContainer,
    this.foreground = AppColors.onSurfaceVariant,
    this.border,
    this.icon,
    this.iconColor,
  });

  /// Gold pill (gold-surface + accent border).
  const Pill.gold({super.key, required this.text, this.icon, this.iconColor})
    : background = AppColors.goldSurface,
      foreground = AppColors.onGoldSurface,
      border = AppColors.accent;

  final String text;
  final Color background;
  final Color foreground;
  final Color? border;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: iconColor ?? foreground),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: AppText.labelSm.copyWith(
              color: foreground,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold progress bar (words learned, rank progress).
class GoldProgressBar extends StatelessWidget {
  const GoldProgressBar({
    super.key,
    required this.value,
    required this.label,
    this.height = 10,
  });

  /// 0 to 1.
  final double value;

  /// Read by screen readers, e.g. "9 of 12 words learned".
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: value.clamp(0.0, 1.0),
      minHeight: height,
      borderRadius: BorderRadius.circular(999),
      color: AppColors.accent,
      backgroundColor: AppColors.surfaceContainer,
      semanticsLabel: label,
    );
  }
}

/// Three stars: filled gold for each star earned, outline for the rest.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 20});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$stars of 3 stars',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 2),
              child: Icon(
                i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size,
                color: i < stars ? AppColors.accent : AppColors.outline,
              ),
            ),
        ],
      ),
    );
  }
}

/// Shows a short message at the bottom of the screen.
void showInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.onSurface,
        duration: const Duration(seconds: 2),
      ),
    );
}
