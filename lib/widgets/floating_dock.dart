import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/audio_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';
import 'cover_art.dart';
import 'now_playing_sheet.dart';

class FloatingDock extends ConsumerWidget {
  const FloatingDock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(audioPlayerProvider);
    final selectedTab = ref.watch(selectedTabProvider);
    final settings = ref.watch(settingsProvider);
    final accent = Color(settings.accentPreset.primaryHex);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (playerState.currentTrack != null) ...[
            _CapsuleMiniPlayer(
              state: playerState,
              accent: accent,
              onTap: () => showNowPlayingSheet(context),
              onPlayPause: () =>
                  ref.read(audioPlayerProvider.notifier).togglePlayPause(),
              onNext: () => ref.read(audioPlayerProvider.notifier).next(),
              onPrevious: () =>
                  ref.read(audioPlayerProvider.notifier).previous(),
            ),
            const SizedBox(height: 10),
          ],
          _CapsuleNavBar(
            selectedIndex: selectedTab,
            accent: accent,
            onSelect: (idx) => ref.read(selectedTabProvider.notifier).select(idx),
          ),
        ],
      ),
    );
  }
}

class _CapsuleMiniPlayer extends StatelessWidget {
  const _CapsuleMiniPlayer({
    required this.state,
    required this.accent,
    required this.onTap,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
  });

  final PlayerSnapshot state;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  Widget build(BuildContext context) {
    final track = state.currentTrack!;

    return GestureDetector(
      onTap: onTap,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v < -250) {
          onNext();
        } else if (v > 250) {
          onPrevious();
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 64,
            padding: const EdgeInsets.fromLTRB(9, 7, 10, 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              color: const Color(0xD9111117),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.13),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                // Circular cover art with live circular progress ring.
                SizedBox.square(
                  dimension: 48,
                  child: CustomPaint(
                    foregroundPainter: _CircularProgressRingPainter(
                      progress: state.progress,
                      accent: accent,
                      trackColor: Colors.white.withValues(alpha: 0.14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3.5),
                      child: CoverArt(
                        seed: track.coverSeed,
                        primaryHex: track.primaryHex,
                        secondaryHex: track.secondaryHex,
                        size: 41,
                        isCircle: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: VoidifyColors.textPrimary,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              track.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: VoidifyColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            ' · ${formatDuration(state.position)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: accent.withValues(alpha: 0.85),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: state.isPlaying ? 'Пауза' : 'Воспроизвести',
                  onPressed: onPlayPause,
                  icon: state.isLoading
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: accent,
                          ),
                        )
                      : Icon(
                          state.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 28,
                          color: VoidifyColors.textPrimary,
                        ),
                ),
                IconButton(
                  tooltip: 'Следующий трек',
                  onPressed: onNext,
                  icon: const Icon(
                    Icons.skip_next_rounded,
                    size: 26,
                    color: VoidifyColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircularProgressRingPainter extends CustomPainter {
  const _CircularProgressRingPainter({
    required this.progress,
    required this.accent,
    required this.trackColor,
  });

  final double progress;
  final Color accent;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 3) / 2;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = trackColor;
    canvas.drawCircle(center, radius, bgPaint);

    final sweep = (progress.clamp(0.0, 1.0)) * math.pi * 2;
    if (sweep <= 0.001) return;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = accent;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arcPaint,
    );

    // Subtle luminous progress tip dot.
    final angle = -math.pi / 2 + sweep;
    final dotPos = Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );
    canvas.drawCircle(dotPos, 2.3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _CircularProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accent != accent;
  }
}

class _CapsuleNavBar extends StatelessWidget {
  const _CapsuleNavBar({
    required this.selectedIndex,
    required this.accent,
    required this.onSelect,
  });

  final int selectedIndex;
  final Color accent;
  final ValueChanged<int> onSelect;

  static const _items = [
    (
      label: 'Главная',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Медиатека',
      icon: Icons.library_music_outlined,
      activeIcon: Icons.library_music_rounded,
    ),
    (
      label: 'Поиск',
      icon: Icons.search_rounded,
      activeIcon: Icons.search_rounded,
    ),
    (
      label: 'Профиль',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: Container(
          height: 64,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            color: const Color(0xDC0E0E14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.65),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final isSelected = i == selectedIndex;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.11)
                          : Colors.transparent,
                      border: isSelected
                          ? Border.all(color: accent.withValues(alpha: 0.32))
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 21,
                          color: isSelected
                              ? VoidifyColors.textPrimary
                              : VoidifyColors.textSecondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? accent
                                : VoidifyColors.textSecondary,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
