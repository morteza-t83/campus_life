import 'package:flutter/material.dart';

/// The five glyph outlines come from the FigCraft phone frame's bottom bar.
class DestinationIcon extends StatelessWidget {
  const DestinationIcon({
    super.key,
    required this.index,
    required this.color,
    required this.selected,
  });

  final int index;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(24),
    painter: _DestinationIconPainter(index, color, selected),
  );
}

class _DestinationIconPainter extends CustomPainter {
  _DestinationIconPainter(this.index, this.color, this.selected);

  final int index;
  final Color color;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final (bounds, outline, detail) = _glyphs[index];
    canvas.save();
    canvas.translate(
      (size.width - bounds.width) / 2,
      (size.height - bounds.height) / 2,
    );
    canvas.drawPath(outline, Paint()..color = const Color(0xffd9d9d9));
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 2 : 1.5;
    canvas.drawPath(outline, stroke);
    canvas.drawPath(detail, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DestinationIconPainter oldDelegate) =>
      oldDelegate.index != index ||
      oldDelegate.color != color ||
      oldDelegate.selected != selected;

  static final _glyphs = <(Size, Path, Path)>[
    // Home
    (
      const Size(18, 20),
      Path()
        ..moveTo(0, 7)
        ..lineTo(9, 0)
        ..lineTo(18, 7)
        ..lineTo(18, 18)
        ..cubicTo(18, 19.105, 17.105, 20, 16, 20)
        ..lineTo(2, 20)
        ..cubicTo(0.895, 20, 0, 19.105, 0, 18)
        ..lineTo(0, 7)
        ..close(),
      Path(),
    ),
    // Timetable
    (
      const Size(18, 20),
      Path()
        ..moveTo(2, 2)
        ..lineTo(16, 2)
        ..cubicTo(17.105, 2, 18, 2.895, 18, 4)
        ..lineTo(18, 18)
        ..cubicTo(18, 19.105, 17.105, 20, 16, 20)
        ..lineTo(2, 20)
        ..cubicTo(0.895, 20, 0, 19.105, 0, 18)
        ..lineTo(0, 4)
        ..cubicTo(0, 2.895, 0.895, 2, 2, 2)
        ..close(),
      Path()
        ..moveTo(5, 0)
        ..lineTo(5, 4)
        ..moveTo(13, 0)
        ..lineTo(13, 4)
        ..moveTo(0, 8)
        ..lineTo(18, 8),
    ),
    // Courses
    (
      const Size(16, 20),
      Path()
        ..moveTo(0, 17.5)
        ..cubicTo(0, 18.881, 1.119, 20, 2.5, 20)
        ..lineTo(16, 20)
        ..lineTo(16, 0)
        ..lineTo(2.5, 0)
        ..cubicTo(1.119, 0, 0, 1.119, 0, 2.5)
        ..lineTo(0, 17.5)
        ..close(),
      Path()
        ..moveTo(0, 17.5)
        ..cubicTo(0, 16.119, 1.119, 15, 2.5, 15)
        ..lineTo(16, 15),
    ),
    // Calendar
    (
      const Size(18, 20),
      Path()
        ..moveTo(16, 2)
        ..lineTo(2, 2)
        ..cubicTo(0.895, 2, 0, 2.895, 0, 4)
        ..lineTo(0, 18)
        ..cubicTo(0, 19.105, 0.895, 20, 2, 20)
        ..lineTo(16, 20)
        ..cubicTo(17.105, 20, 18, 19.105, 18, 18)
        ..lineTo(18, 4)
        ..cubicTo(18, 2.895, 17.105, 2, 16, 2)
        ..close(),
      Path()
        ..moveTo(13, 0)
        ..lineTo(13, 4)
        ..moveTo(5, 0)
        ..lineTo(5, 4)
        ..moveTo(0, 8)
        ..lineTo(18, 8),
    ),
    // Profile
    (
      const Size(16, 18),
      Path()
        ..moveTo(8, 8)
        ..cubicTo(10.209, 8, 12, 6.209, 12, 4)
        ..cubicTo(12, 1.791, 10.209, 0, 8, 0)
        ..cubicTo(5.791, 0, 4, 1.791, 4, 4)
        ..cubicTo(4, 6.209, 5.791, 8, 8, 8)
        ..close(),
      Path()
        ..moveTo(16, 18)
        ..lineTo(16, 16)
        ..cubicTo(16, 13.791, 14.209, 12, 12, 12)
        ..lineTo(4, 12)
        ..cubicTo(1.791, 12, 0, 13.791, 0, 16)
        ..lineTo(0, 18),
    ),
  ];
}
