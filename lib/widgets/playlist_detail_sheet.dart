import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/track.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';
import 'cover_art.dart';
import 'track_tile.dart';

Future<void> showCollectionSheet({
  required BuildContext context,
  required String title,
  required String subtitle,
  required List<Track> tracks,
  required int coverSeed,
  required int primaryHex,
  required int secondaryHex,
  String? deletablePlaylistId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF09090E),
    builder: (ctx) => _CollectionSheetBody(
      title: title,
      subtitle: subtitle,
      tracks: tracks,
      coverSeed: coverSeed,
      primaryHex: primaryHex,
      secondaryHex: secondaryHex,
      deletablePlaylistId: deletablePlaylistId,
    ),
  );
}

class _CollectionSheetBody extends ConsumerWidget {
  const _CollectionSheetBody({
    required this.title,
    required this.subtitle,
    required this.tracks,
    required this.coverSeed,
    required this.primaryHex,
    required this.secondaryHex,
    this.deletablePlaylistId,
  });

  final String title;
  final String subtitle;
  final List<Track> tracks;
  final int coverSeed;
  final int primaryHex;
  final int secondaryHex;
  final String? deletablePlaylistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final accent = Color(settings.accentPreset.primaryHex);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, controller) {
        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CoverArt(
                  seed: coverSeed,
                  primaryHex: primaryHex,
                  secondaryHex: secondaryHex,
                  size: 84,
                  borderRadius: 20,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: VoidifyTypography.heading(
                          settings,
                          fontSize: settings.usePacificoHeadings ? 23 : 21,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: VoidifyColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tracks.length} трек.',
                        style: TextStyle(
                          fontSize: 12,
                          color: accent.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: VoidifyColors.textPrimary,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: tracks.isEmpty
                        ? null
                        : () {
                            ref.read(audioPlayerProvider.notifier).playQueue(
                                  tracks,
                                  startIndex: 0,
                                  contextTitle: title,
                                );
                            Navigator.pop(context);
                          },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text(
                      'Слушать',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (deletablePlaylistId != null) ...[
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: 'Удалить плейлист',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0x22EF4444),
                      foregroundColor: const Color(0xFFFCA5A5),
                      fixedSize: const Size(50, 50),
                    ),
                    onPressed: () async {
                      await ref
                          .read(libraryProvider.notifier)
                          .deletePlaylist(deletablePlaylistId!);
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            if (tracks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'Здесь пока нет треков.\nДобавьте их через значок сердечка или меню трека.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: VoidifyColors.textSecondary),
                  ),
                ),
              )
            else
              ...tracks.asMap().entries.map((entry) {
                final idx = entry.key;
                final track = entry.value;
                return TrackTile(
                  track: track,
                  showSourceBadge: true,
                  onTap: () => ref.read(audioPlayerProvider.notifier).playQueue(
                        tracks,
                        startIndex: idx,
                        contextTitle: title,
                      ),
                  trailingAction: deletablePlaylistId != null
                      ? IconButton(
                          tooltip: 'Убрать из плейлиста',
                          onPressed: () {
                            ref
                                .read(libraryProvider.notifier)
                                .removeTrackFromPlaylist(
                                  deletablePlaylistId!,
                                  track.id,
                                );
                            Navigator.pop(context);
                          },
                          icon: const Icon(
                            Icons.remove_circle_outline_rounded,
                            size: 20,
                            color: VoidifyColors.textTertiary,
                          ),
                        )
                      : null,
                );
              }),
          ],
        );
      },
    );
  }
}
