import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.seed,
    required this.primaryHex,
    required this.secondaryHex,
    this.size = 56,
    this.borderRadius = 14,
    this.isCircle = false,
    this.showGlyph = false,
  });

  final int seed;
  final int primaryHex;
  final int secondaryHex;
  final double size;
  final double borderRadius;
  final bool isCircle;
  final bool showGlyph;

  @override
  Widget build(BuildContext context) {
    final painter = _CoverArtPainter(
      seed: seed,
      primary: Color(primaryHex),
      secondary: Color(secondaryHex),
    );

    final art = CustomPaint(
      size: Size.square(size),
      painter: painter,
      child: showGlyph
          ? Center(
              child: Icon(
                Icons.graphic_eq_rounded,
                size: size * 0.36,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            )
          : null,
    );

    if (isCircle) {
      return ClipOval(child: SizedBox.square(dimension: size, child: art));
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox.square(dimension: size, child: art),
    );
  }
}

class _CoverArtPainter extends CustomPainter {
  const _CoverArtPainter({
    required this.seed,
    required this.primary,
    required this.secondary,
  });

  final int seed;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rng = math.Random(seed);

    // Rich nocturnal diagonal gradient base.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            secondary,
            Color.lerp(secondary, Colors.black, 0.65)!,
            Color.lerp(Colors.black, primary, 0.24)!,
          ],
        ).createShader(rect),
    );

    // Atmospheric orb.
    final orbCenter = Offset(
      size.width * (0.28 + rng.nextDouble() * 0.44),
      size.height * (0.26 + rng.nextDouble() * 0.42),
    );
    canvas.drawCircle(
      orbCenter,
      size.width * 0.56,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: 0.52),
            primary.withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: orbCenter, radius: size.width * 0.56)),
    );

    // Minimalist dot-matrix halftone layer matching Voidify's visual DNA.
    final grid = size.width >= 90 ? 10 : 7;
    final step = size.width / (grid + 1);
    final phase = rng.nextDouble() * math.pi * 2;
    final dotPaint = Paint();

    for (int row = 1; row <= grid; row++) {
      for (int col = 1; col <= grid; col++) {
        final cx = col * step;
        final cy = row * step;
        final nx = (col / (grid + 1)) - 0.5;
        final ny = (row / (grid + 1)) - 0.5;
        final dist = math.sqrt(nx * nx + ny * ny);
        final wave = 0.5 + 0.5 * math.sin((nx * 5.2 + ny * 4.1) + phase);
        final intensity = ((1.0 - dist * 1.45) * 0.65 + wave * 0.35).clamp(0.0, 1.0);
        if (intensity < 0.28) continue;

        final radius = step * 0.28 * intensity;
        dotPaint.color = Color.lerp(primary, Colors.white, intensity * 0.45)!
            .withValues(alpha: 0.14 + intensity * 0.68);
        canvas.drawCircle(Offset(cx, cy), radius, dotPaint);
      }
    }

    // Subtle hairline orbital arc on larger covers.
    if (size.width >= 52) {
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.16);
      canvas.drawCircle(
        Offset(size.width * 0.5, size.height * 0.5),
        size.width * 0.34,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CoverArtPainter oldDelegate) {
    return oldDelegate.seed != seed ||
        oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary;
  }
}
