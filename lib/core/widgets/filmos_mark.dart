import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The FilmOS brand mark — "The Frame."
///
/// Four cinema framing brackets enclose a central aperture dot: everything in
/// frame, under control. The brackets are the brand (gold); the dot can switch
/// to [AppColors.red] to signal a live / rolling shoot day.
///
/// Pure geometry, so it stays crisp from a 16px app glyph to a login hero.
class FilmOsMark extends StatelessWidget {
  final double size;
  final Color? color;
  final Color? dotColor;

  const FilmOsMark({
    super.key,
    this.size = 32,
    this.color,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _FrameMarkPainter(
          color: c,
          dotColor: dotColor ?? c,
        ),
      ),
    );
  }
}

class _FrameMarkPainter extends CustomPainter {
  final Color color;
  final Color dotColor;

  _FrameMarkPainter({required this.color, required this.dotColor});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = s * 0.1;
    final arm = s * 0.3;
    final pad = stroke / 2;
    final near = pad;
    final far = s - pad;

    final bracket = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Each corner is an L — a horizontal arm and a vertical arm meeting at it.
    void corner(Offset c, double dx, double dy) {
      canvas.drawLine(c, c.translate(arm * dx, 0), bracket);
      canvas.drawLine(c, c.translate(0, arm * dy), bracket);
    }

    corner(Offset(near, near), 1, 1); // top-left
    corner(Offset(far, near), -1, 1); // top-right
    corner(Offset(near, far), 1, -1); // bottom-left
    corner(Offset(far, far), -1, -1); // bottom-right

    // Aperture / record dot at the optical center.
    canvas.drawCircle(
      Offset(s / 2, s / 2),
      s * 0.12,
      Paint()..color = dotColor,
    );
  }

  @override
  bool shouldRepaint(_FrameMarkPainter old) =>
      old.color != color || old.dotColor != dotColor;
}
