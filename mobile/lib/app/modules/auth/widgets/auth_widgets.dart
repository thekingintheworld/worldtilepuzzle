import 'package:flutter/material.dart';

import '../../../game/khmer.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/ornaments.dart';

/// The thin gold frame with Kbach corners around M2 / M3.
class KbachFrame extends StatelessWidget {
  const KbachFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gold = AppColors.accent.withValues(alpha: 0.4);
    return Container(
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: gold, width: 1.5),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 8,
            left: 8,
            child: KbachCorner(color: gold, size: 36, simple: true),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: KbachCorner(
              color: gold,
              size: 36,
              simple: true,
              flipX: true,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// A tile like on the board, for logos and pictures (not tappable).
class PictureTile extends StatelessWidget {
  const PictureTile(
    this.piece, {
    super.key,
    this.width = 64,
    this.locked = false,
    this.borderColor,
  });

  final String piece;
  final double width;
  final bool locked;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width / 0.75,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: locked
            ? AppColors.lockedSurface
            : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(width * 0.18),
        border: Border.all(
          color: borderColor ?? (locked ? AppColors.outline : AppColors.accent),
          width: locked ? 1 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: locked ? const Color(0xFFB8AFA3) : const Color(0xFFD4C5AE),
            offset: Offset(0, locked ? 3 : 4),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            display(piece),
            style: TextStyle(
              fontSize: width * 0.34,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: locked ? AppColors.onLockedSurface : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// The logo: a tile with the app name under it.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, required this.piece});

  final String piece;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PictureTile(piece, width: 56),
      const SizedBox(height: 10),
      Text(
        'ល្បែងផ្គុំពាក្យខ្មែរ',
        style: AppText.titleMd.copyWith(color: AppColors.primary),
      ),
      Text(
        'Khmer Word Mahjong',
        style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant),
      ),
    ],
  );
}

/// Three small tiles in a row.
class TileRow extends StatelessWidget {
  const TileRow(this.pieces, {super.key});

  final List<String> pieces;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final p in pieces)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: PictureTile(p, width: 36),
        ),
    ],
  );
}

/// A lotus between two curved lines.
class LotusDivider extends StatelessWidget {
  const LotusDivider({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 96,
    height: 36,
    child: CustomPaint(painter: _LotusPainter()),
  );
}

class _LotusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 24);
    final gold = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;
    final line = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final petal = Path()
      ..moveTo(32, 3)
      ..cubicTo(35, 10, 39, 14, 46, 17)
      ..cubicTo(39, 17, 35, 16, 32, 21)
      ..cubicTo(29, 16, 25, 17, 18, 17)
      ..cubicTo(25, 14, 29, 10, 32, 3)
      ..close();
    canvas.drawPath(petal, gold);
    canvas.drawPath(
      Path()
        ..moveTo(6, 17)
        ..cubicTo(12, 17, 16, 15, 20, 12),
      line,
    );
    canvas.drawPath(
      Path()
        ..moveTo(58, 17)
        ..cubicTo(52, 17, 48, 15, 44, 12),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A labelled text field. A red border and an error line when [error] is set.
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.obscure = false,
    this.onToggleObscure,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final bool obscure;

  /// Shows the eye button when set (password fields).
  final VoidCallback? onToggleObscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );
    final hasError = error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.labelLg.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(height: 6),
        TextField(
          key: ValueKey('field-$label'),
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          style: AppText.bodyMd.copyWith(color: AppColors.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.bodyMd.copyWith(color: AppColors.outline),
            filled: true,
            fillColor: AppColors.surfaceContainerLowest,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            enabledBorder: hasError
                ? border(AppColors.error, 2)
                : border(AppColors.outlineVariant),
            focusedBorder: hasError
                ? border(AppColors.error, 2)
                : border(AppColors.accent, 2),
            suffixIcon: onToggleObscure == null
                ? null
                : IconButton(
                    tooltip: obscure ? 'Show password' : 'Hide password',
                    onPressed: onToggleObscure,
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.error, size: 16, color: AppColors.error),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  error!,
                  style: AppText.labelSm.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// "—— or ——"
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider(color: AppColors.outlineVariant)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          'or',
          style: AppText.labelSm.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ),
      const Expanded(child: Divider(color: AppColors.outlineVariant)),
    ],
  );
}
