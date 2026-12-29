import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';

class AmoledBackdrop extends StatelessWidget {
  const AmoledBackdrop({
    super.key,
    required this.settings,
    required this.child,
  });

  final AppSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final customPath = settings.customBackgroundPath;
    final hasCustom = customPath != null && File(customPath).existsSync();
    final accent = Color(settings.accentPreset.primaryHex);

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        if (hasCustom)
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: settings.backgroundBlur,
                sigmaY: settings.backgroundBlur,
              ),
              child: Image.file(
                File(customPath),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          )
        else if (settings.backdropPreset != BackdropPreset.amoledVoid)
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: settings.backgroundBlur * 0.65,
                sigmaY: settings.backgroundBlur * 0.65,
              ),
              child: CustomPaint(
                painter: _PresetBackdropPainter(
                  preset: settings.backdropPreset,
                  accent: accent,
                ),
              ),
            ),
          ),
        // Dim layer & bottom vignette for guaranteed readability on AMOLED.
        if (hasCustom || settings.backdropPreset != BackdropPreset.amoledVoid)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: settings.backgroundDim),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: (settings.backgroundDim * 0.55).clamp(0.0, 0.9)),
                    Colors.black.withValues(alpha: settings.backgroundDim.clamp(0.15, 0.92)),
                    Colors.black.withValues(alpha: (settings.backgroundDim + 0.25).clamp(0.4, 0.98)),
                  ],
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}

class _PresetBackdropPainter extends CustomPainter {
  const _PresetBackdropPainter({
    required this.preset,
    required this.accent,
  });

  final BackdropPreset preset;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = Colors.black);

    switch (preset) {
      case BackdropPreset.amoledVoid:
        return;
      case BackdropPreset.starlightGrain:
        _drawGlow(
          canvas,
          size,
          const Offset(0.25, 0.12),
          size.width * 0.72,
          accent.withValues(alpha: 0.28),
        );
        _drawGlow(
          canvas,
          size,
          const Offset(0.85, 0.45),
          size.width * 0.55,
          const Color(0xFF334155).withValues(alpha: 0.30),
        );
        final rng = math.Random(77);
        final starPaint = Paint()..color = Colors.white;
        for (int i = 0; i < 160; i++) {
          final dx = rng.nextDouble() * size.width;
          final dy = rng.nextDouble() * size.height;
          final r = 0.5 + rng.nextDouble() * 1.4;
          starPaint.color = Colors.white.withValues(alpha: 0.08 + rng.nextDouble() * 0.32);
          canvas.drawCircle(Offset(dx, dy), r, starPaint);
        }
      case BackdropPreset.violetNebula:
        _drawGlow(
          canvas,
          size,
          const Offset(0.2, 0.14),
          size.width * 0.85,
          const Color(0xFF6D28D9).withValues(alpha: 0.55),
        );
        _drawGlow(
          canvas,
          size,
          const Offset(0.82, 0.38),
          size.width * 0.7,
          const Color(0xFF1E1B4B).withValues(alpha: 0.75),
        );
        _drawGlow(
          canvas,
          size,
          const Offset(0.5, 0.82),
          size.width * 0.65,
          accent.withValues(alpha: 0.22),
        );
      case BackdropPreset.crimsonDusk:
        _drawGlow(
          canvas,
          size,
          const Offset(0.18, 0.18),
          size.width * 0.8,
          const Color(0xFF9F1239).withValues(alpha: 0.50),
        );
        _drawGlow(
          canvas,
          size,
          const Offset(0.84, 0.56),
          size.width * 0.75,
          const Color(0xFF450A0A).withValues(alpha: 0.70),
        );
      case BackdropPreset.slateHorizon:
        _drawGlow(
          canvas,
          size,
          const Offset(0.5, 0.08),
          size.width * 0.95,
          const Color(0xFF0E7490).withValues(alpha: 0.38),
        );
        _drawGlow(
          canvas,
          size,
          const Offset(0.2, 0.65),
          size.width * 0.75,
          const Color(0xFF1E293B).withValues(alpha: 0.62),
        );
    }
  }

  void _drawGlow(
    Canvas canvas,
    Size size,
    Offset fractionalCenter,
    double radius,
    Color color,
  ) {
    final center = Offset(size.width * fractionalCenter.dx, size.height * fractionalCenter.dy);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _PresetBackdropPainter oldDelegate) {
    return oldDelegate.preset != preset || oldDelegate.accent != accent;
  }
}
