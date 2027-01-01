import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Resolution-independent glass: soft colour, a thin spectral rim and reflected
/// light. The surface is still so reading and answering never involves motion.
class LearningQuestionBubble extends StatelessWidget {
  const LearningQuestionBubble({
    super.key,
    required this.child,
    this.variant = 0,
  });
  final Widget child;
  final int variant;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 4),
      child: CustomPaint(
        painter: _BubblePainter(variant),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: bounds.maxWidth < 500 ? 26 : 48,
              vertical: bounds.maxWidth < 500 ? 40 : 52,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}

Path _bubblePath(Size size, int variant) {
  final r = math.min(size.width, size.height) * (size.width < 500 ? .18 : .30);
  final radii = switch (variant % 3) {
    0 => BorderRadius.only(
      topLeft: Radius.elliptical(r * 1.7, r),
      topRight: Radius.elliptical(r * 1.1, r * 1.4),
      bottomLeft: Radius.elliptical(r, r * 1.5),
      bottomRight: Radius.elliptical(r * 1.8, r),
    ),
    1 => BorderRadius.only(
      topLeft: Radius.circular(r * .65),
      topRight: Radius.elliptical(r * 1.8, r * 1.1),
      bottomLeft: Radius.elliptical(r * 1.8, r * 1.1),
      bottomRight: Radius.circular(r * .65),
    ),
    _ => BorderRadius.only(
      topLeft: Radius.elliptical(r * 1.8, r * .9),
      topRight: Radius.circular(r * .8),
      bottomLeft: Radius.circular(r * .8),
      bottomRight: Radius.elliptical(r * 1.8, r * .9),
    ),
  };
  return Path()..addRRect(radii.toRRect(Offset.zero & size));
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter(this.variant);
  final int variant;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = _bubblePath(size, variant);
    canvas.drawPath(
      path.shift(const Offset(0, 12)),
      Paint()
        ..color = const Color(0x167C72AF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF2FCFB),
            Color(0xFFFBFAFF),
            Color(0xFFF6F1FD),
            Color(0xFFFFF7F3),
          ],
          stops: [0, .38, .72, 1],
        ).createShader(rect),
    );
    canvas.save();
    canvas.clipPath(path);
    // Subtle coloured refraction at the sides, with a quiet reading surface.
    for (final light in [
      (const Alignment(-1.05, -.6), const Color(0x664DE2DC)),
      (const Alignment(.95, -.5), const Color(0x5079CFFC)),
      (const Alignment(.7, 1.2), const Color(0x60D9AAFF)),
      (const Alignment(-.8, .95), const Color(0x48FFC9C0)),
    ]) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: light.$1,
            radius: .9,
            colors: [light.$2, light.$2.withValues(alpha: 0)],
          ).createShader(rect),
      );
    }
    canvas.drawOval(
      Rect.fromLTWH(
        size.width * .08,
        -size.height * .19,
        size.width * .74,
        size.height * .48,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: .8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.restore();
    // A broader refracted edge under the fine rim gives the shell depth.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..shader = const SweepGradient(
          colors: [
            Color(0x66A9E5F8),
            Color(0x55E5C3FC),
            Color(0x44FFCEDA),
            Color(0x55B0F2DB),
            Color(0x66A9E5F8),
          ],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = const SweepGradient(
          center: Alignment(.1, -.15),
          colors: [
            Color(0xFFA9E5F8),
            Color(0xFFE5C3FC),
            Color(0xFFFFCEDA),
            Color(0xFFB0F2DB),
            Color(0xFFFFFFFF),
            Color(0xFFA9E5F8),
          ],
        ).createShader(rect),
    );
    canvas.save();
    canvas.translate(size.width * .004, size.height * .006);
    canvas.scale(.992, .988);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: .85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.restore();
    final gleam = Path()
      ..moveTo(size.width * .13, size.height * .04)
      ..cubicTo(
        size.width * .26,
        size.height * .014,
        size.width * .48,
        size.height * .018,
        size.width * .62,
        size.height * .047,
      );
    canvas.drawPath(
      gleam,
      Paint()
        ..color = Colors.white.withValues(alpha: .95)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) =>
      oldDelegate.variant != variant;
}
