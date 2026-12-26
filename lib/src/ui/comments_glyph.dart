import 'package:flutter/widgets.dart';

class CommentsGlyph extends StatelessWidget {
  const new({
    required this.shape,
    required this.color,
    this.size = 22,
    super.key,
  });

  final double size;

  final CommentsGlyphShape shape;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: .square(size),
    painter: _GlyphPainter(shape: shape, color: color),
  );
}

class _GlyphPainter extends CustomPainter {
  const new({required this.shape, required this.color});

  final CommentsGlyphShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = .stroke
      ..strokeWidth = 2
      ..strokeCap = .round
      ..strokeJoin = .round;
    final (width, height) = (size.width, size.height);
    final path = switch (shape) {
      .cross =>
        Path()
          ..moveTo(width * 0.25, height * 0.25)
          ..lineTo(width * 0.75, height * 0.75)
          ..moveTo(width * 0.75, height * 0.25)
          ..lineTo(width * 0.25, height * 0.75),
      .plus =>
        Path()
          ..moveTo(width * 0.5, height * 0.15)
          ..lineTo(width * 0.5, height * 0.85)
          ..moveTo(width * 0.15, height * 0.5)
          ..lineTo(width * 0.85, height * 0.5),
      .back =>
        Path()
          ..moveTo(width * 0.62, height * 0.2)
          ..lineTo(width * 0.32, height * 0.5)
          ..lineTo(width * 0.62, height * 0.8),
      .bubble =>
        Path()
          ..moveTo(width * 0.24, height * 0.92)
          ..lineTo(width * 0.24, height * 0.74)
          ..lineTo(width * 0.2, height * 0.74)
          ..quadraticBezierTo(
            width * 0.06,
            height * 0.74,
            width * 0.06,
            height * 0.6,
          )
          ..lineTo(width * 0.06, height * 0.26)
          ..quadraticBezierTo(
            width * 0.06,
            height * 0.12,
            width * 0.2,
            height * 0.12,
          )
          ..lineTo(width * 0.8, height * 0.12)
          ..quadraticBezierTo(
            width * 0.94,
            height * 0.12,
            width * 0.94,
            height * 0.26,
          )
          ..lineTo(width * 0.94, height * 0.6)
          ..quadraticBezierTo(
            width * 0.94,
            height * 0.74,
            width * 0.8,
            height * 0.74,
          )
          ..lineTo(width * 0.46, height * 0.74)
          ..close(),
    };
    canvas.drawPath(path, pen);
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      shape != oldDelegate.shape || color != oldDelegate.color;
}

/// The signs the tool draws itself, so it needs no icon font.
enum CommentsGlyphShape { bubble, cross, plus, back }
