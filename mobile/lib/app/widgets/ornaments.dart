import 'package:flutter/material.dart';

// Gold ornaments, drawn from the SVGs in
// docs/design/mobile/m1_splash/code.html (same paths, same viewBox).
// Used by the splash screen and the gold cards (guest cards, profile, daily).

/// Kbach corner (viewBox 48 × 48). Draws the top-left corner; flip it with
/// [flipX] / [flipY] for the other three.
///
/// [simple]: only the outer curve and the dot, as on the cards
/// (guest cards, profile, daily). The full one is used on the splash frame.
class KbachCorner extends StatelessWidget {
  const KbachCorner({
    super.key,
    required this.color,
    this.size = 40,
    this.flipX = false,
    this.flipY = false,
    this.simple = false,
  });

  final Color color;
  final double size;
  final bool flipX;
  final bool flipY;
  final bool simple;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flipX ? -1 : 1,
      scaleY: flipY ? -1 : 1,
      child: CustomPaint(
        size: Size.square(size),
        painter: _KbachCornerPainter(color, simple: simple),
      ),
    );
  }
}

class _KbachCornerPainter extends CustomPainter {
  _KbachCornerPainter(this.color, {required this.simple});

  final Color color;
  final bool simple;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);

    final outer = Path()
      ..moveTo(4, 22)
      ..cubicTo(4, 11, 11, 4, 22, 4);
    if (simple) {
      canvas
        ..drawPath(outer, _stroke(color, 2))
        ..drawCircle(const Offset(9, 9), 2, _fill(color));
      return;
    }

    final inner = Path()
      ..moveTo(8, 26)
      ..cubicTo(8, 15, 15, 8, 26, 8);
    final leaf = Path()
      ..moveTo(12, 12)
      ..cubicTo(14, 8, 18, 6, 22, 6)
      ..cubicTo(18, 10, 14, 14, 12, 12)
      ..close();

    canvas
      ..drawPath(outer, _stroke(color, 2))
      ..drawPath(inner, _stroke(color, 1.25))
      ..drawPath(leaf, _fill(color.withValues(alpha: color.a * 0.35)))
      ..drawCircle(const Offset(9, 9), 2, _fill(color));
  }

  @override
  bool shouldRepaint(_KbachCornerPainter old) =>
      old.color != color || old.simple != simple;
}

/// Small lotus at the top of the frame (viewBox 64 × 28).
class LotusOrnament extends StatelessWidget {
  const LotusOrnament({super.key, required this.color, this.width = 48});

  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, width * 28 / 64),
      painter: _LotusPainter(color),
    );
  }
}

class _LotusPainter extends CustomPainter {
  _LotusPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);

    final petal = Path()
      ..moveTo(32, 4)
      ..cubicTo(35, 12, 39, 18, 46, 22)
      ..cubicTo(39, 22, 35, 20, 32, 24)
      ..cubicTo(29, 20, 25, 22, 18, 22)
      ..cubicTo(25, 18, 29, 12, 32, 4)
      ..close();
    final left = Path()
      ..moveTo(10, 22)
      ..cubicTo(16, 22, 20, 20, 24, 16);
    final right = Path()
      ..moveTo(54, 22)
      ..cubicTo(48, 22, 44, 20, 40, 16);

    canvas
      ..drawPath(petal, _fill(color.withValues(alpha: color.a * 0.3)))
      ..drawPath(petal, _stroke(color, 1.5)..strokeJoin = StrokeJoin.round)
      ..drawPath(left, _stroke(color, 1.25))
      ..drawPath(right, _stroke(color, 1.25));
  }

  @override
  bool shouldRepaint(_LotusPainter old) => old.color != color;
}

/// Soft Angkor temple silhouette behind the tiles (viewBox 320 × 180).
class AngkorSilhouette extends StatelessWidget {
  const AngkorSilhouette({super.key, required this.color, this.width = 288});

  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, width * 180 / 320),
      painter: _AngkorPainter(color),
    );
  }
}

class _AngkorPainter extends CustomPainter {
  _AngkorPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320);
    final paint = _fill(color);

    RRect box(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

    Path tower(List<Offset> points) => Path()..addPolygon(points, true);

    canvas
      // Base terrace
      ..drawRRect(box(24, 148, 272, 12, 3), paint)
      ..drawRRect(box(44, 136, 232, 12, 2), paint)
      // Left, center and right towers
      ..drawPath(
        tower(const [
          Offset(68, 136),
          Offset(76, 74),
          Offset(84, 62),
          Offset(92, 74),
          Offset(100, 136),
        ]),
        paint,
      )
      ..drawPath(
        tower(const [
          Offset(132, 136),
          Offset(142, 48),
          Offset(152, 24),
          Offset(160, 12),
          Offset(168, 24),
          Offset(178, 48),
          Offset(188, 136),
        ]),
        paint,
      )
      ..drawPath(
        tower(const [
          Offset(220, 136),
          Offset(228, 74),
          Offset(236, 62),
          Offset(244, 74),
          Offset(252, 136),
        ]),
        paint,
      )
      // Galleries between the towers
      ..drawRRect(box(96, 108, 40, 28, 2), paint)
      ..drawRRect(box(184, 108, 40, 28, 2), paint);
  }

  @override
  bool shouldRepaint(_AngkorPainter old) => old.color != color;
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

Paint _fill(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.fill;
