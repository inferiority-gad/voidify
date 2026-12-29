import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/demo_catalog.dart';
import '../models/app_settings.dart';
import '../models/playlist.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/dot_matrix_hero.dart';
import '../widgets/playlist_detail_sheet.dart';
import '../widgets/track_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final playerState = ref.watch(audioPlayerProvider);
    final library = ref.watch(libraryProvider);
    final accent = Color(settings.accentPreset.primaryHex);

    final isPlayingMyTaste =
        playerState.isPlaying && playerState.activeContextTitle == 'Мой вкус';

    final forYou = DemoCatalog.curatedPlaylists
        .where((p) => p.section == PlaylistSection.forYou)
        .toList();
    final discoveries = DemoCatalog.curatedPlaylists
        .where((p) => p.section == PlaylistSection.discoveries)
        .toList();
    final recentTracks = DemoCatalog.resolveTracks(library.recentTrackIds);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 178),
      children: [
        // Branded Voidify header.
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 18),
            child: Row(
              children: [
                _VoidifyLogoMark(accent: accent),
                const SizedBox(width: 10),
                Text(
                  'Voidify',
                  style: VoidifyTypography.pacifico(
                    fontSize: 27,
                    color: VoidifyColors.textPrimary,
                    height: 1.05,
                  ),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  tooltip: 'Настройки и оформление',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    foregroundColor: VoidifyColors.textPrimary,
                  ),
                  onPressed: () =>
                      ref.read(selectedTabProvider.notifier).select(3),
                  icon: const Icon(Icons.tune_rounded, size: 20),
                ),
              ],
            ),
          ),
        ),

        // Hero block: dot-matrix / pixel graphic + title + subtitle + Play button.
        DotMatrixHero(
          settings: settings,
          isPlayingMyTaste: isPlayingMyTaste,
          onPlayTap: () {
            final notifier = ref.read(audioPlayerProvider.notifier);
            if (playerState.activeContextTitle == 'Мой вкус') {
              notifier.togglePlayPause();
            } else {
              notifier.playQueue(
                DemoCatalog.tracks,
                startIndex: 0,
                contextTitle: 'Мой вкус',
              );
            }
          },
          onCardTap: () => showCollectionSheet(
            context: context,
            title: 'Мой вкус',
            subtitle: 'Ночные оттенки ваших жанров',
            tracks: DemoCatalog.tracks,
            coverSeed: 101,
            primaryHex: settings.accentPreset.primaryHex,
            secondaryHex: settings.accentPreset.secondaryHex,
          ),
        ),

        const SizedBox(height: 28),
        _SectionHeader(
          title: 'Для вас',
          subtitle: 'Персональные подборки',
          settings: settings,
        ),
        const SizedBox(height: 12),
        _PlaylistCarousel(playlists: forYou),

        const SizedBox(height: 26),
        _SectionHeader(
          title: 'Открытия',
          subtitle: 'Свежие ночные ритмы',
          settings: settings,
        ),
        const SizedBox(height: 12),
        _PlaylistCarousel(playlists: discoveries),

        const SizedBox(height: 26),
        _SectionHeader(
          title: 'Недавнее',
          subtitle: 'История прослушиваний',
          settings: settings,
        ),
        const SizedBox(height: 12),
        if (recentTracks.isEmpty)
          const Text(
            'Нажмите Play, чтобы здесь появились недавние треки.',
            style: TextStyle(color: VoidifyColors.textSecondary),
          )
        else
          SizedBox(
            height: 162,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recentTracks.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final track = recentTracks[index];
                final isCurrent = playerState.currentTrack?.id == track.id;
                return SizedBox(
                  width: 126,
                  child: GestureDetector(
                    onTap: () => ref
                        .read(audioPlayerProvider.notifier)
                        .playTrack(track, queue: recentTracks, contextTitle: 'Недавнее'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CoverArt(
                              seed: track.coverSeed,
                              primaryHex: track.primaryHex,
                              secondaryHex: track.secondaryHex,
                              size: 120,
                              borderRadius: 20,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black.withValues(alpha: 0.72),
                                  border: Border.all(
                                    color: isCurrent
                                        ? accent
                                        : Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Icon(
                                  isCurrent && playerState.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 18,
                                  color: isCurrent
                                      ? accent
                                      : VoidifyColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VoidifyColors.textPrimary,
                          ),
                        ),
                        Text(
                          track.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: VoidifyColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

        const SizedBox(height: 24),
        _SectionHeader(
          title: 'Тестовые треки',
          subtitle: 'Встроенное аудио · работает офлайн',
          settings: settings,
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: const Color(0xFF0A0A0F).withValues(alpha: 0.85),
            border: Border.all(color: VoidifyColors.subtleBorder),
          ),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            children: DemoCatalog.tracks.asMap().entries.map((entry) {
              final idx = entry.key;
              final track = entry.value;
              return TrackTile(
                track: track,
                onTap: () => ref.read(audioPlayerProvider.notifier).playQueue(
                      DemoCatalog.tracks,
                      startIndex: idx,
                      contextTitle: 'Мой вкус',
                    ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _VoidifyLogoMark extends StatelessWidget {
  const _VoidifyLogoMark({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0C0C12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.28),
            blurRadius: 16,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accent.withValues(alpha: 0.72), width: 1.6),
            ),
          ),
          const Icon(
            Icons.play_arrow_rounded,
            size: 16,
            color: VoidifyColors.textPrimary,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.settings,
  });

  final String title;
  final String subtitle;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: VoidifyTypography.heading(
            settings,
            fontSize: settings.usePacificoHeadings ? 22 : 20,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: VoidifyColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PlaylistCarousel extends ConsumerWidget {
  const _PlaylistCarousel({required this.playlists});

  final List<VoidifyPlaylist> playlists;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 204,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: playlists.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final playlist = playlists[index];
          final tracks = DemoCatalog.resolveTracks(playlist.trackIds);

          return SizedBox(
            width: 152,
            child: GestureDetector(
              onTap: () => showCollectionSheet(
                context: context,
                title: playlist.title,
                subtitle: playlist.subtitle,
                tracks: tracks,
                coverSeed: playlist.coverSeed,
                primaryHex: playlist.primaryHex,
                secondaryHex: playlist.secondaryHex,
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: const Color(0xFF0C0C12).withValues(alpha: 0.88),
                  border: Border.all(color: VoidifyColors.subtleBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CoverArt(
                          seed: playlist.coverSeed,
                          primaryHex: playlist.primaryHex,
                          secondaryHex: playlist.secondaryHex,
                          size: 132,
                          borderRadius: 16,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(7),
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.72),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => ref
                                  .read(audioPlayerProvider.notifier)
                                  .playQueue(
                                    tracks,
                                    contextTitle: playlist.title,
                                  ),
                              child: const Padding(
                                padding: EdgeInsets.all(7),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  size: 18,
                                  color: VoidifyColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      playlist.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: VoidifyColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      playlist.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: VoidifyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
