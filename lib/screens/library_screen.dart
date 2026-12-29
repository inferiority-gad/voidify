import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/demo_catalog.dart';
import '../models/playlist.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/voidify_theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/create_playlist_dialog.dart';
import '../widgets/playlist_detail_sheet.dart';

enum _LibraryTab {
  all('Все'),
  playlists('Плейлисты'),
  albums('Альбомы'),
  artists('Исполнители');

  const _LibraryTab(this.label);
  final String label;
}

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  _LibraryTab _selectedTab = _LibraryTab.all;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final library = ref.watch(libraryProvider);
    final accent = Color(settings.accentPreset.primaryHex);

    final favoriteTracks =
        DemoCatalog.resolveTracks(library.favoriteIds.toList());
    final downloadedTracks =
        DemoCatalog.tracks.where((t) => t.isDownloaded).toList();
    final albums = DemoCatalog.albums;
    final artists = DemoCatalog.artists;

    final showPinned =
        _selectedTab == _LibraryTab.all || _selectedTab == _LibraryTab.playlists;
    final showPlaylists =
        _selectedTab == _LibraryTab.all || _selectedTab == _LibraryTab.playlists;
    final showAlbums =
        _selectedTab == _LibraryTab.all || _selectedTab == _LibraryTab.albums;
    final showArtists =
        _selectedTab == _LibraryTab.all || _selectedTab == _LibraryTab.artists;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 178),
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Медиатека',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VoidifyTypography.heading(
                      settings,
                      fontSize: settings.usePacificoHeadings ? 26 : 24,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.09),
                    foregroundColor: VoidifyColors.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () => showCreatePlaylistDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Плейлист'),
                ),
              ],
            ),
          ),
        ),

        // Tabs: Все, Плейлисты, Альбомы, Исполнители.
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _LibraryTab.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final tab = _LibraryTab.values[idx];
              final selected = tab == _selectedTab;
              return ChoiceChip(
                selected: selected,
                label: Text(tab.label),
                showCheckmark: false,
                selectedColor: VoidifyColors.textPrimary,
                backgroundColor: Colors.white.withValues(alpha: 0.07),
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? VoidifyColors.amoledBlack
                      : VoidifyColors.textPrimary,
                ),
                side: BorderSide(
                  color: selected
                      ? Colors.transparent
                      : Colors.white.withValues(alpha: 0.10),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                onSelected: (_) => setState(() => _selectedTab = tab),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Featured cards: «Любимые» and «Скачанные».
        if (showPinned) ...[
          Row(
            children: [
              Expanded(
                child: _PinnedCollectionCard(
                  title: 'Любимые',
                  subtitle: '${favoriteTracks.length} трек.',
                  icon: Icons.favorite_rounded,
                  primaryColor: accent,
                  secondaryColor: Color(settings.accentPreset.secondaryHex),
                  onTap: () => showCollectionSheet(
                    context: context,
                    title: 'Любимые',
                    subtitle: 'Ваши отмеченные треки',
                    tracks: favoriteTracks,
                    coverSeed: 707,
                    primaryHex: settings.accentPreset.primaryHex,
                    secondaryHex: settings.accentPreset.secondaryHex,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PinnedCollectionCard(
                  title: 'Скачанные',
                  subtitle: '${downloadedTracks.length} офлайн',
                  icon: Icons.download_done_rounded,
                  primaryColor: const Color(0xFF67E8F9),
                  secondaryColor: const Color(0xFF083344),
                  onTap: () => showCollectionSheet(
                    context: context,
                    title: 'Скачанные',
                    subtitle: 'Доступны без интернета',
                    tracks: downloadedTracks,
                    coverSeed: 808,
                    primaryHex: 0xFF67E8F9,
                    secondaryHex: 0xFF083344,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
        ],

        if (showPlaylists) ...[
          Row(
            children: [
              Text(
                'Ваши плейлисты',
                style: VoidifyTypography.heading(
                  settings,
                  fontSize: settings.usePacificoHeadings ? 20 : 18,
                ),
              ),
              const Spacer(),
              Text(
                '${library.userPlaylists.length}',
                style: const TextStyle(
                  fontSize: 13,
                  color: VoidifyColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (library.userPlaylists.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withValues(alpha: 0.04),
                border: Border.all(color: VoidifyColors.subtleBorder),
              ),
              child: const Text(
                'Создайте первый пользовательский плейлист кнопкой «+ Плейлист».',
                style: TextStyle(color: VoidifyColors.textSecondary),
              ),
            )
          else
            ...library.userPlaylists.map((p) => _PlaylistRow(playlist: p)),
          const SizedBox(height: 22),
          Text(
            'Подборки Voidify',
            style: VoidifyTypography.heading(
              settings,
              fontSize: settings.usePacificoHeadings ? 20 : 18,
            ),
          ),
          const SizedBox(height: 12),
          ...DemoCatalog.curatedPlaylists
              .take(4)
              .map((p) => _PlaylistRow(playlist: p)),
          const SizedBox(height: 20),
        ],

        if (showAlbums) ...[
          Text(
            'Альбомы',
            style: VoidifyTypography.heading(
              settings,
              fontSize: settings.usePacificoHeadings ? 20 : 18,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: albums.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.86,
            ),
            itemBuilder: (context, idx) {
              final album = albums[idx];
              final tracks = DemoCatalog.resolveTracks(album.trackIds);
              return GestureDetector(
                onTap: () => showCollectionSheet(
                  context: context,
                  title: album.title,
                  subtitle: '${album.artist} · ${album.year}',
                  tracks: tracks,
                  coverSeed: album.coverSeed,
                  primaryHex: album.primaryHex,
                  secondaryHex: album.secondaryHex,
                ),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xFF0C0C12).withValues(alpha: 0.88),
                    border: Border.all(color: VoidifyColors.subtleBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Center(
                          child: CoverArt(
                            seed: album.coverSeed,
                            primaryHex: album.primaryHex,
                            secondaryHex: album.secondaryHex,
                            size: 136,
                            borderRadius: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        album.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: VoidifyColors.textPrimary,
                        ),
                      ),
                      Text(
                        album.artist,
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
          const SizedBox(height: 22),
        ],

        if (showArtists) ...[
          Text(
            'Исполнители',
            style: VoidifyTypography.heading(
              settings,
              fontSize: settings.usePacificoHeadings ? 20 : 18,
            ),
          ),
          const SizedBox(height: 12),
          ...artists.map((artist) {
            final tracks = DemoCatalog.resolveTracks(artist.trackIds);
            return ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              leading: CoverArt(
                seed: artist.coverSeed,
                primaryHex: artist.primaryHex,
                secondaryHex: artist.secondaryHex,
                size: 52,
                isCircle: true,
              ),
              title: Text(
                artist.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: VoidifyColors.textPrimary,
                ),
              ),
              subtitle: Text(
                '${artist.genre} · ${tracks.length} трек.',
                style: const TextStyle(
                  fontSize: 12,
                  color: VoidifyColors.textSecondary,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.play_arrow_rounded),
                onPressed: () => ref.read(audioPlayerProvider.notifier).playQueue(
                      tracks,
                      contextTitle: artist.name,
                    ),
              ),
              onTap: () => showCollectionSheet(
                context: context,
                title: artist.name,
                subtitle: artist.genre,
                tracks: tracks,
                coverSeed: artist.coverSeed,
                primaryHex: artist.primaryHex,
                secondaryHex: artist.secondaryHex,
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _PinnedCollectionCard extends StatelessWidget {
  const _PinnedCollectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              secondaryColor.withValues(alpha: 0.92),
              const Color(0xFF0A0A0F),
            ],
          ),
          border: Border.all(color: primaryColor.withValues(alpha: 0.30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.withValues(alpha: 0.22),
              ),
              child: Icon(icon, size: 20, color: primaryColor),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: VoidifyColors.textPrimary,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistRow extends ConsumerWidget {
  const _PlaylistRow({required this.playlist});

  final VoidifyPlaylist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = DemoCatalog.resolveTracks(playlist.trackIds);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: const Color(0xFF0C0C12).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => showCollectionSheet(
            context: context,
            title: playlist.title,
            subtitle: playlist.subtitle,
            tracks: tracks,
            coverSeed: playlist.coverSeed,
            primaryHex: playlist.primaryHex,
            secondaryHex: playlist.secondaryHex,
            deletablePlaylistId: playlist.isUserCreated ? playlist.id : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                CoverArt(
                  seed: playlist.coverSeed,
                  primaryHex: playlist.primaryHex,
                  secondaryHex: playlist.secondaryHex,
                  size: 56,
                  borderRadius: 14,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: VoidifyColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${playlist.isUserCreated ? 'Мой плейлист' : 'Voidify'} · ${tracks.length} трек.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: VoidifyColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Воспроизвести',
                  onPressed: tracks.isEmpty
                      ? null
                      : () => ref.read(audioPlayerProvider.notifier).playQueue(
                            tracks,
                            contextTitle: playlist.title,
                          ),
                  icon: const Icon(
                    Icons.play_circle_fill_rounded,
                    size: 32,
                    color: VoidifyColors.textPrimary,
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
