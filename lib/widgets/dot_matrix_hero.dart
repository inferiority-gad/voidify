import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../theme/voidify_theme.dart';

class DotMatrixHero extends StatefulWidget {
  const DotMatrixHero({
    super.key,
    required this.settings,
    required this.isPlayingMyTaste,
    required this.onPlayTap,
    required this.onCardTap,
  });

  final AppSettings settings;
  final bool isPlayingMyTaste;
  final VoidCallback onPlayTap;
  final VoidCallback onCardTap;

  @override
  State<DotMatrixHero> createState() => _DotMatrixHeroState();
}

class _DotMatrixHeroState extends State<DotMatrixHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(widget.settings.accentPreset.primaryHex);
    final secondary = Color(widget.settings.accentPreset.secondaryHex);

    return GestureDetector(
      onTap: widget.onCardTap,
      child: Container(
        height: 296,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: const Color(0xFF07070B),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: widget.isPlayingMyTaste ? 0.24 : 0.10),
              blurRadius: 36,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Animated dot-matrix / pixel nocturnal artwork.
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _DotMatrixHeroPainter(
                    phase: _pulseController.value * math.pi * 2,
                    accent: accent,
                    secondary: secondary,
                    isPlaying: widget.isPlayingMyTaste,
                  ),
                );
              },
            ),
            // Dark gradient scrim keeping typography razor crisp.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.22),
                      Colors.black.withValues(alpha: 0.12),
                      Colors.black.withValues(alpha: 0.78),
                      Colors.black.withValues(alpha: 0.94),
                    ],
                    stops: const [0.0, 0.32, 0.72, 1.0],
                  ),
                ),
              ),
            ),
            // Content layer.
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.black.withValues(alpha: 0.50),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.isPlayingMyTaste
                                      ? accent
                                      : Colors.white.withValues(alpha: 0.75),
                                ),
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  widget.isPlayingMyTaste
                                      ? 'ИГРАЕТ СЕЙЧАС'
                                      : 'ПЕРСОНАЛЬНЫЙ ПОТОК',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: VoidifyColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '5 треков · WAV',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.62),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Мой вкус',
                              style: VoidifyTypography.pacifico(
                                fontSize: 23,
                                color: accent,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Ночные оттенки\nваших жанров',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: VoidifyColors.textPrimary,
                                height: 1.08,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Large circular Play button.
                      Semantics(
                        button: true,
                        label: widget.isPlayingMyTaste
                            ? 'Пауза Мой вкус'
                            : 'Воспроизвести Мой вкус',
                        child: Material(
                          color: VoidifyColors.textPrimary,
                          shape: const CircleBorder(),
                          elevation: 8,
                          shadowColor: accent.withValues(alpha: 0.45),
                          child: InkWell(
                            onTap: widget.onPlayTap,
                            customBorder: const CircleBorder(),
                            child: SizedBox(
                              width: 64,
                              height: 64,
                              child: Icon(
                                widget.isPlayingMyTaste
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 34,
                                color: VoidifyColors.amoledBlack,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotMatrixHeroPainter extends CustomPainter {
  const _DotMatrixHeroPainter({
    required this.phase,
    required this.accent,
    required this.secondary,
    required this.isPlaying,
  });

  final double phase;
  final Color accent;
  final Color secondary;
  final bool isPlaying;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Deep nocturnal ambient base.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.35, -0.35),
          radius: 1.15,
          colors: [
            secondary.withValues(alpha: 0.85),
            const Color(0xFF0A0A10),
            const Color(0xFF030305),
          ],
        ).createShader(rect),
    );

    // Crisp dot-matrix / pixel field arranged as an undulating acoustic wave & moon disc.
    const cols = 28;
    const rows = 18;
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final speed = isPlaying ? 1.0 : 0.45;
    final moonCenter = Offset(size.width * 0.68, size.height * 0.36);
    final moonRadius = size.height * 0.34;
    final dotPaint = Paint();

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cx = (c + 0.5) * cellW;
        final cy = (r + 0.5) * cellH;
        final nx = c / cols;
        final ny = r / rows;

        // Wave crest through the middle.
        final waveY = 0.46 +
            0.13 * math.sin(nx * math.pi * 2.7 + phase * speed) +
            0.05 * math.cos(nx * math.pi * 5.2 - phase * speed * 1.4);
        final waveBand = math.exp(-math.pow((ny - waveY) / 0.14, 2));

        // Crescent-like pixel moon glow.
        final dMoon = (Offset(cx, cy) - moonCenter).distance;
        final dShadow = (Offset(cx, cy) - (moonCenter + Offset(-moonRadius * 0.38, -moonRadius * 0.12))).distance;
        final moonFactor = (dMoon < moonRadius && dShadow > moonRadius * 0.68)
            ? (1.0 - (dMoon / moonRadius) * 0.4)
            : 0.0;

        // Subtle background shimmer matrix.
        final shimmer = 0.12 +
            0.09 * math.sin(nx * 14.0 + ny * 9.0 + phase * 0.7);

        final energy = (shimmer + waveBand * 0.72 + moonFactor * 0.85).clamp(0.0, 1.0);
        if (energy < 0.18) continue;

        final usePixel = (r + c) % 5 == 0 && energy > 0.55;
        final color = Color.lerp(
          accent.withValues(alpha: 0.35),
          Colors.white,
          (energy - 0.35).clamp(0.0, 1.0) * 0.68,
        )!
            .withValues(alpha: (0.14 + energy * 0.78).clamp(0.0, 0.92));

        dotPaint.color = color;
        final radius = math.min(cellW, cellH) * (0.14 + energy * 0.24);
        if (usePixel) {
          final side = radius * 1.75;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(cx, cy), width: side, height: side),
              const Radius.circular(1.8),
            ),
            dotPaint,
          );
        } else {
          canvas.drawCircle(Offset(cx, cy), radius, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotMatrixHeroPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.accent != accent ||
        oldDelegate.secondary != secondary ||
        oldDelegate.isPlaying != isPlaying;
  }
}
