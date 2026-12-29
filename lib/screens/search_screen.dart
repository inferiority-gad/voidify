import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/demo_catalog.dart';
import '../models/track.dart';
import '../providers/audio_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/playlist_detail_sheet.dart';
import '../widgets/track_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: value.length),
    );
    ref.read(searchProvider.notifier).setQuery(value);
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(searchProvider);
    final settings = ref.watch(settingsProvider);
    final accent = Color(settings.accentPreset.primaryHex);

    final pool = DemoCatalog.allPlayableTracks
        .where((t) => t.source == search.source)
        .toList();

    final q = search.query.trim().toLowerCase();
    final g = search.selectedGenre?.toLowerCase();

    final matchedTracks = pool.where((t) {
      final matchesGenre = g == null || t.genre.toLowerCase().contains(g);
      final matchesQuery = q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.artist.toLowerCase().contains(q) ||
          t.album.toLowerCase().contains(q) ||
          t.genre.toLowerCase().contains(q);
      return matchesGenre && matchesQuery;
    }).toList();

    final matchedArtists = DemoCatalog.artists
        .where((a) =>
            search.source == TrackSource.local &&
            (q.isEmpty ||
                a.name.toLowerCase().contains(q) ||
                a.genre.toLowerCase().contains(q)) &&
            (g == null || a.genre.toLowerCase().contains(g)))
        .toList();

    final matchedAlbums = DemoCatalog.albums
        .where((a) =>
            search.source == TrackSource.local &&
            (q.isEmpty ||
                a.title.toLowerCase().contains(q) ||
                a.artist.toLowerCase().contains(q) ||
                a.genre.toLowerCase().contains(q)) &&
            (g == null || a.genre.toLowerCase().contains(g)))
        .toList();

    final matchedPlaylists = DemoCatalog.curatedPlaylists
        .where((p) =>
            q.isEmpty ||
            p.title.toLowerCase().contains(q) ||
            p.subtitle.toLowerCase().contains(q))
        .toList();

    final hasQuery = q.isNotEmpty || g != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 178),
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Поиск',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VoidifyTypography.heading(
                      settings,
                      fontSize: settings.usePacificoHeadings ? 26 : 24,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _SourceSelectorButton(
                  selected: search.source,
                  accent: accent,
                  onSelected: (src) =>
                      ref.read(searchProvider.notifier).setSource(src),
                ),
              ],
            ),
          ),
        ),

        // Search input pill.
        TextField(
          controller: _controller,
          onChanged: (v) => ref.read(searchProvider.notifier).setQuery(v),
          onSubmitted: (v) => ref.read(searchProvider.notifier).commitQuery(v),
          style: const TextStyle(color: VoidifyColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Треки, артисты, жанры…',
            hintStyle: const TextStyle(color: VoidifyColors.textTertiary),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: VoidifyColors.textSecondary,
            ),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Очистить',
                    onPressed: () {
                      _controller.clear();
                      ref.read(searchProvider.notifier).clear();
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: VoidifyColors.textSecondary,
                    ),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFF12121A).withValues(alpha: 0.92),
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: const BorderSide(color: VoidifyColors.glassBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide(color: accent, width: 1.4),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Source notice for YouTube / SoundCloud (honest Stage 1 demo status).
        if (search.source != TrackSource.local) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: _sourceColor(search.source).withValues(alpha: 0.11),
              border: Border.all(
                color: _sourceColor(search.source).withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: _sourceColor(search.source),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Источник ${search.source.label}: демо-превью этапа 1. '
                    'Прямой стриминг по API подключится на следующем этапе.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: VoidifyColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Filter chips.
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SearchFilter.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final f = SearchFilter.values[idx];
              final selected = search.filter == f;
              return ChoiceChip(
                selected: selected,
                label: Text(f.label),
                showCheckmark: false,
                selectedColor: VoidifyColors.textPrimary,
                backgroundColor: Colors.white.withValues(alpha: 0.07),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? VoidifyColors.amoledBlack
                      : VoidifyColors.textPrimary,
                ),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                onSelected: (_) =>
                    ref.read(searchProvider.notifier).setFilter(f),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Recent queries when no active filter.
        if (!hasQuery && search.recentQueries.isNotEmpty) ...[
          const Text(
            'Недавние запросы',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: VoidifyColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: search.recentQueries.map((item) {
              return ActionChip(
                backgroundColor: Colors.white.withValues(alpha: 0.07),
                side: const BorderSide(color: VoidifyColors.subtleBorder),
                label: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 12,
                    color: VoidifyColors.textPrimary,
                  ),
                ),
                onPressed: () => _applyQuery(item),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
        ],

        // Genre tiles.
        if (!hasQuery) ...[
          const Text(
            'Жанры и настроение',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VoidifyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: DemoCatalog.genres.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.35,
            ),
            itemBuilder: (context, idx) {
              final genre = DemoCatalog.genres[idx];
              final name = genre['name'] as String;
              final primary = Color(genre['color'] as int);
              final secondary = Color(genre['secondary'] as int);
              return GestureDetector(
                onTap: () =>
                    ref.read(searchProvider.notifier).selectGenre(name),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: [
                        secondary.withValues(alpha: 0.9),
                        const Color(0xFF0A0A0F),
                      ],
                    ),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: VoidifyColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ] else if (g != null) ...[
          Row(
            children: [
              Chip(
                label: Text('Жанр: ${search.selectedGenre}'),
                deleteIcon: const Icon(Icons.close_rounded, size: 16),
                onDeleted: () =>
                    ref.read(searchProvider.notifier).selectGenre(null),
                backgroundColor: accent.withValues(alpha: 0.16),
                side: BorderSide(color: accent.withValues(alpha: 0.45)),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],

        // Results: Tracks.
        if (search.filter == SearchFilter.all ||
            search.filter == SearchFilter.tracks) ...[
          Text(
            'Треки · ${search.source.label}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: VoidifyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (matchedTracks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'По этому запросу треки не найдены.',
                style: TextStyle(color: VoidifyColors.textSecondary),
              ),
            )
          else
            ...matchedTracks.map((track) => TrackTile(
                  track: track,
                  showSourceBadge: true,
                  onTap: () => ref.read(audioPlayerProvider.notifier).playTrack(
                        track,
                        queue: matchedTracks,
                        contextTitle: 'Поиск · ${search.source.shortLabel}',
                      ),
                )),
          const SizedBox(height: 16),
        ],

        // Artists.
        if ((search.filter == SearchFilter.all ||
                search.filter == SearchFilter.artists) &&
            matchedArtists.isNotEmpty &&
            (hasQuery || search.filter == SearchFilter.artists)) ...[
          const Text(
            'Исполнители',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: VoidifyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...matchedArtists.map((a) {
            final tracks = DemoCatalog.resolveTracks(a.trackIds);
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 6),
              leading: CoverArt(
                seed: a.coverSeed,
                primaryHex: a.primaryHex,
                secondaryHex: a.secondaryHex,
                size: 46,
                isCircle: true,
              ),
              title: Text(a.name),
              subtitle: Text(a.genre),
              onTap: () => showCollectionSheet(
                context: context,
                title: a.name,
                subtitle: a.genre,
                tracks: tracks,
                coverSeed: a.coverSeed,
                primaryHex: a.primaryHex,
                secondaryHex: a.secondaryHex,
              ),
            );
          }),
          const SizedBox(height: 12),
        ],

        // Albums.
        if ((search.filter == SearchFilter.all ||
                search.filter == SearchFilter.albums) &&
            matchedAlbums.isNotEmpty &&
            (hasQuery || search.filter == SearchFilter.albums)) ...[
          const Text(
            'Альбомы',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: VoidifyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...matchedAlbums.map((a) {
            final tracks = DemoCatalog.resolveTracks(a.trackIds);
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 6),
              leading: CoverArt(
                seed: a.coverSeed,
                primaryHex: a.primaryHex,
                secondaryHex: a.secondaryHex,
                size: 46,
                borderRadius: 12,
              ),
              title: Text(a.title),
              subtitle: Text(a.artist),
              onTap: () => showCollectionSheet(
                context: context,
                title: a.title,
                subtitle: '${a.artist} · ${a.year}',
                tracks: tracks,
                coverSeed: a.coverSeed,
                primaryHex: a.primaryHex,
                secondaryHex: a.secondaryHex,
              ),
            );
          }),
          const SizedBox(height: 12),
        ],

        // Playlists.
        if ((search.filter == SearchFilter.all ||
                search.filter == SearchFilter.playlists) &&
            matchedPlaylists.isNotEmpty &&
            (hasQuery || search.filter == SearchFilter.playlists)) ...[
          const Text(
            'Плейлисты',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: VoidifyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...matchedPlaylists.map((p) {
            final tracks = DemoCatalog.resolveTracks(p.trackIds);
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 6),
              leading: CoverArt(
                seed: p.coverSeed,
                primaryHex: p.primaryHex,
                secondaryHex: p.secondaryHex,
                size: 46,
                borderRadius: 12,
              ),
              title: Text(p.title),
              subtitle: Text(p.subtitle),
              onTap: () => showCollectionSheet(
                context: context,
                title: p.title,
                subtitle: p.subtitle,
                tracks: tracks,
                coverSeed: p.coverSeed,
                primaryHex: p.primaryHex,
                secondaryHex: p.secondaryHex,
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _SourceSelectorButton extends StatelessWidget {
  const _SourceSelectorButton({
    required this.selected,
    required this.accent,
    required this.onSelected,
  });

  final TrackSource selected;
  final Color accent;
  final ValueChanged<TrackSource> onSelected;

  @override
  Widget build(BuildContext context) {
    final sourceColor = _sourceColor(selected);

    return PopupMenuButton<TrackSource>(
      initialValue: selected,
      color: const Color(0xFF13131C),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: VoidifyColors.glassBorder),
      ),
      onSelected: onSelected,
      itemBuilder: (context) => TrackSource.values.map((src) {
        final active = src == selected;
        return PopupMenuItem<TrackSource>(
          value: src,
          child: Row(
            children: [
              Icon(
                _sourceIcon(src),
                size: 18,
                color: _sourceColor(src),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  src.label,
                  style: TextStyle(
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: VoidifyColors.textPrimary,
                  ),
                ),
              ),
              if (active) Icon(Icons.check_rounded, size: 18, color: accent),
            ],
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: const Color(0xFF14141D),
          border: Border.all(color: sourceColor.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_sourceIcon(selected), size: 16, color: sourceColor),
            const SizedBox(width: 6),
            Text(
              selected.label == 'Локальные файлы'
                  ? 'Локальные'
                  : selected.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: VoidifyColors.textPrimary,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: VoidifyColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

IconData _sourceIcon(TrackSource src) => switch (src) {
      TrackSource.local => Icons.folder_rounded,
      TrackSource.youtube => Icons.play_circle_outline_rounded,
      TrackSource.soundcloud => Icons.cloud_queue_rounded,
    };

Color _sourceColor(TrackSource src) => switch (src) {
      TrackSource.local => const Color(0xFFA78BFA),
      TrackSource.youtube => const Color(0xFFFF6B6B),
      TrackSource.soundcloud => const Color(0xFFFB923C),
    };
