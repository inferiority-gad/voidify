import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/track.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';
import 'cover_art.dart';

class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.showSourceBadge = false,
    this.trailingAction,
  });

  final Track track;
  final VoidCallback onTap;
  final bool showSourceBadge;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(audioPlayerProvider);
    final library = ref.watch(libraryProvider);
    final settings = ref.watch(settingsProvider);
    final accent = Color(settings.accentPreset.primaryHex);

    final isCurrent = playerState.currentTrack?.id == track.id;
    final isPlaying = isCurrent && playerState.isPlaying;
    final isFav = library.isFavorite(track.id);

    return Material(
      color: isCurrent ? accent.withValues(alpha: 0.09) : Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  CoverArt(
                    seed: track.coverSeed,
                    primaryHex: track.primaryHex,
                    secondaryHex: track.secondaryHex,
                    size: 50,
                    borderRadius: 14,
                  ),
                  if (isCurrent)
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.black.withValues(alpha: 0.48),
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.pause_rounded,
                        color: accent,
                        size: 24,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isCurrent ? accent : VoidifyColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (showSourceBadge || track.source != TrackSource.local) ...[
                          _SourceMiniBadge(source: track.source),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            '${track.artist} · ${track.genre}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: VoidifyColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isFav ? 'Убрать из любимых' : 'В любимые',
                onPressed: () =>
                    ref.read(libraryProvider.notifier).toggleFavorite(track.id),
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 20,
                  color: isFav ? accent : VoidifyColors.textTertiary,
                ),
              ),
              if (trailingAction != null)
                trailingAction!
              else
                IconButton(
                  tooltip: 'Добавить в плейлист',
                  onPressed: () => showAddToPlaylistSheet(context, track),
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    size: 20,
                    color: VoidifyColors.textTertiary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceMiniBadge extends StatelessWidget {
  const _SourceMiniBadge({required this.source});

  final TrackSource source;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (source) {
      TrackSource.local => ('WAV', const Color(0xFFA1A1AA)),
      TrackSource.youtube => ('YT', const Color(0xFFFF6B6B)),
      TrackSource.soundcloud => ('SC', const Color(0xFFFB923C)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

Future<void> showAddToPlaylistSheet(BuildContext context, Track track) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF0C0C12),
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) {
        final playlists = ref.watch(libraryProvider).userPlaylists;
        final accent = Color(ref.watch(settingsProvider).accentPreset.primaryHex);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Добавить «${track.title}»',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: VoidifyColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (playlists.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Сначала создайте плейлист в разделе «Медиатека».',
                      style: TextStyle(color: VoidifyColors.textSecondary),
                    ),
                  )
                else
                  ...playlists.map((p) {
                    final alreadyIn = p.trackIds.contains(track.id);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CoverArt(
                        seed: p.coverSeed,
                        primaryHex: p.primaryHex,
                        secondaryHex: p.secondaryHex,
                        size: 42,
                        borderRadius: 12,
                      ),
                      title: Text(
                        p.title,
                        style: const TextStyle(
                          color: VoidifyColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${p.trackIds.length} трек.',
                        style: const TextStyle(color: VoidifyColors.textSecondary),
                      ),
                      trailing: Icon(
                        alreadyIn
                            ? Icons.check_circle_rounded
                            : Icons.add_circle_outline_rounded,
                        color: alreadyIn ? accent : VoidifyColors.textSecondary,
                      ),
                      onTap: () async {
                        if (alreadyIn) {
                          await ref
                              .read(libraryProvider.notifier)
                              .removeTrackFromPlaylist(p.id, track.id);
                        } else {
                          await ref
                              .read(libraryProvider.notifier)
                              .addTrackToPlaylist(p.id, track.id);
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                alreadyIn
                                    ? 'Удалено из «${p.title}»'
                                    : 'Добавлено в «${p.title}»',
                              ),
                            ),
                          );
                        }
                      },
                    );
                  }),
              ],
            ),
          ),
        );
      },
    ),
  );
}
