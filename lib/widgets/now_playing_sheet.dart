import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';
import 'cover_art.dart';
import 'track_tile.dart';

Future<void> showNowPlayingSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const NowPlayingSheet(),
  );
}

class NowPlayingSheet extends ConsumerWidget {
  const NowPlayingSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioPlayerProvider);
    final settings = ref.watch(settingsProvider);
    final library = ref.watch(libraryProvider);
    final accent = Color(settings.accentPreset.primaryHex);
    final track = state.currentTrack;

    if (track == null) return const SizedBox.shrink();

    final isFav = library.isFavorite(track.id);
    final totalMs = state.duration.inMilliseconds.clamp(1, 100000000);
    final posMs = state.position.inMilliseconds.clamp(0, totalMs);

    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(Color(track.secondaryHex), Colors.black, 0.35)!,
            const Color(0xFF060609),
            Colors.black,
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.65,
        maxChildSize: 0.96,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              // Header.
              Row(
                children: [
                  IconButton(
                    tooltip: 'Свернуть',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'ИГРАЕТ ИЗ',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: Colors.white.withValues(alpha: 0.52),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.activeContextTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VoidifyColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Добавить в плейлист',
                    onPressed: () => showAddToPlaylistSheet(context, track),
                    icon: const Icon(Icons.playlist_add_rounded, size: 24),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Large circular cover with orbital progress arc.
              Center(
                child: SizedBox.square(
                  dimension: 274,
                  child: CustomPaint(
                    foregroundPainter: _FullRingPainter(
                      progress: state.progress,
                      accent: accent,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(
                                alpha: state.isPlaying ? 0.28 : 0.12,
                              ),
                              blurRadius: 42,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: CoverArt(
                          seed: track.coverSeed,
                          primaryHex: track.primaryHex,
                          secondaryHex: track.secondaryHex,
                          size: 246,
                          isCircle: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Title, artist, favorite.
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VoidifyTypography.heading(
                            settings,
                            fontSize: settings.usePacificoHeadings ? 26 : 24,
                            color: VoidifyColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${track.artist} · ${track.album}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: VoidifyColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isFav ? 'Убрать из любимых' : 'В любимые',
                    onPressed: () => ref
                        .read(libraryProvider.notifier)
                        .toggleFavorite(track.id),
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? accent : VoidifyColors.textSecondary,
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Seekbar.
              Slider(
                value: posMs.toDouble(),
                min: 0,
                max: totalMs.toDouble(),
                onChanged: (value) {
                  ref
                      .read(audioPlayerProvider.notifier)
                      .seek(Duration(milliseconds: value.round()));
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatDuration(state.position),
                      style: const TextStyle(
                        fontSize: 12,
                        color: VoidifyColors.textSecondary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      track.genre,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: accent.withValues(alpha: 0.9),
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      formatDuration(state.duration),
                      style: const TextStyle(
                        fontSize: 12,
                        color: VoidifyColors.textSecondary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Transport controls.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Перемешать',
                    onPressed: () =>
                        ref.read(audioPlayerProvider.notifier).toggleShuffle(),
                    icon: Icon(
                      Icons.shuffle_rounded,
                      color: state.shuffleEnabled
                          ? accent
                          : VoidifyColors.textSecondary,
                      size: 24,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Предыдущий трек',
                    onPressed: () =>
                        ref.read(audioPlayerProvider.notifier).previous(),
                    icon: const Icon(
                      Icons.skip_previous_rounded,
                      size: 38,
                      color: VoidifyColors.textPrimary,
                    ),
                  ),
                  Material(
                    color: VoidifyColors.textPrimary,
                    shape: const CircleBorder(),
                    elevation: 8,
                    shadowColor: accent.withValues(alpha: 0.45),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => ref
                          .read(audioPlayerProvider.notifier)
                          .togglePlayPause(),
                      child: SizedBox.square(
                        dimension: 74,
                        child: state.isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(22),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.black,
                                ),
                              )
                            : Icon(
                                state.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 40,
                                color: Colors.black,
                              ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Следующий трек',
                    onPressed: () =>
                        ref.read(audioPlayerProvider.notifier).next(),
                    icon: const Icon(
                      Icons.skip_next_rounded,
                      size: 38,
                      color: VoidifyColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Повтор',
                    onPressed: () =>
                        ref.read(audioPlayerProvider.notifier).cycleRepeatMode(),
                    icon: Icon(
                      state.repeatMode == VoidifyRepeatMode.one
                          ? Icons.repeat_one_rounded
                          : Icons.repeat_rounded,
                      color: state.repeatMode == VoidifyRepeatMode.off
                          ? VoidifyColors.textSecondary
                          : accent,
                      size: 24,
                    ),
                  ),
                ],
              ),

              if (state.errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: const Color(0x28EF4444),
                    border: Border.all(color: const Color(0x55EF4444)),
                  ),
                  child: Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                  ),
                ),
              ],

              const SizedBox(height: 30),
              Text(
                'Очередь воспроизведения (${state.queue.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: VoidifyColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ...state.queue.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                return TrackTile(
                  track: item,
                  onTap: () => ref.read(audioPlayerProvider.notifier).playQueue(
                        state.queue,
                        startIndex: idx,
                        contextTitle: state.activeContextTitle,
                      ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _FullRingPainter extends CustomPainter {
  const _FullRingPainter({
    required this.progress,
    required this.accent,
  });

  final double progress;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 6) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.white.withValues(alpha: 0.12),
    );

    final sweep = progress.clamp(0.0, 1.0) * math.pi * 2;
    if (sweep <= 0.001) return;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = accent,
    );

    final angle = -math.pi / 2 + sweep;
    canvas.drawCircle(
      Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      ),
      4.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _FullRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accent != accent;
  }
}
