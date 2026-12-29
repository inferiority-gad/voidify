import '../models/playlist.dart';
import '../models/track.dart';

class DemoCatalog {
  const DemoCatalog._();

  static const List<Track> tracks = [
    Track(
      id: 'lunar_pulse',
      title: 'Лунный пульс',
      artist: 'Kuroi Shade',
      album: 'Ночные частоты',
      genre: 'Ambient',
      duration: Duration(seconds: 18),
      source: TrackSource.local,
      assetPath: 'assets/audio/lunar_pulse.wav',
      coverSeed: 101,
      primaryHex: 0xFFA78BFA,
      secondaryHex: 0xFF1E1B4B,
      bpm: 82,
    ),
    Track(
      id: 'neon_rain',
      title: 'Неоновый дождь',
      artist: 'Vespera',
      album: 'Стеклянные кварталы',
      genre: 'Synthwave',
      duration: Duration(seconds: 18),
      source: TrackSource.local,
      assetPath: 'assets/audio/neon_rain.wav',
      coverSeed: 202,
      primaryHex: 0xFF67E8F9,
      secondaryHex: 0xFF164E63,
      bpm: 96,
    ),
    Track(
      id: 'midnight_tram',
      title: 'Полуночный трамвай',
      artist: 'Nocturne Lab',
      album: 'Тихий маршрут',
      genre: 'Lo-Fi',
      duration: Duration(seconds: 18),
      source: TrackSource.local,
      assetPath: 'assets/audio/midnight_tram.wav',
      coverSeed: 303,
      primaryHex: 0xFFFCD34D,
      secondaryHex: 0xFF451A03,
      bpm: 74,
    ),
    Track(
      id: 'echo_void',
      title: 'Эхо пустоты',
      artist: 'Mireia',
      album: 'За горизонтом звука',
      genre: 'Dark Ambient',
      duration: Duration(seconds: 18),
      source: TrackSource.local,
      assetPath: 'assets/audio/echo_void.wav',
      coverSeed: 404,
      primaryHex: 0xFFFB7185,
      secondaryHex: 0xFF4C0519,
      bpm: 68,
    ),
    Track(
      id: 'north_wind',
      title: 'Северный ветер',
      artist: 'Solis & Kael',
      album: 'Холодное эхо',
      genre: 'Chillwave',
      duration: Duration(seconds: 18),
      source: TrackSource.local,
      assetPath: 'assets/audio/north_wind.wav',
      coverSeed: 505,
      primaryHex: 0xFF93C5FD,
      secondaryHex: 0xFF172554,
      bpm: 90,
    ),
  ];

  // Demo metadata entries for YouTube & SoundCloud source tabs (Stage 1 preview).
  // Selecting any of them plays a matching local nocturnal preview loop so playback works offline.
  static const List<Track> remotePreviewTracks = [
    Track(
      id: 'yt_night_drive',
      title: 'Ночной дрифт (Mix)',
      artist: 'Dreamwave Radio',
      album: 'YouTube Demo',
      genre: 'Synthwave',
      duration: Duration(seconds: 18),
      source: TrackSource.youtube,
      assetPath: 'assets/audio/neon_rain.wav',
      coverSeed: 612,
      primaryHex: 0xFFFF5A5F,
      secondaryHex: 0xFF2B0B0E,
      isDownloaded: false,
      bpm: 96,
    ),
    Track(
      id: 'yt_lofi_balcony',
      title: 'Дождь на балконе 03:00',
      artist: 'Kino Beats',
      album: 'YouTube Demo',
      genre: 'Lo-Fi',
      duration: Duration(seconds: 18),
      source: TrackSource.youtube,
      assetPath: 'assets/audio/midnight_tram.wav',
      coverSeed: 644,
      primaryHex: 0xFFFCA5A5,
      secondaryHex: 0xFF271315,
      isDownloaded: false,
      bpm: 74,
    ),
    Track(
      id: 'sc_void_session',
      title: 'Void Session #09',
      artist: 'Subterra Tape',
      album: 'SoundCloud Demo',
      genre: 'Dark Ambient',
      duration: Duration(seconds: 18),
      source: TrackSource.soundcloud,
      assetPath: 'assets/audio/echo_void.wav',
      coverSeed: 731,
      primaryHex: 0xFFFB923C,
      secondaryHex: 0xFF2A1407,
      isDownloaded: false,
      bpm: 68,
    ),
    Track(
      id: 'sc_orbital_lights',
      title: 'Орбитальные огни',
      artist: 'Aether Archive',
      album: 'SoundCloud Demo',
      genre: 'Ambient',
      duration: Duration(seconds: 18),
      source: TrackSource.soundcloud,
      assetPath: 'assets/audio/lunar_pulse.wav',
      coverSeed: 788,
      primaryHex: 0xFFFDBA74,
      secondaryHex: 0xFF1F1610,
      isDownloaded: false,
      bpm: 82,
    ),
  ];

  static const List<Track> allPlayableTracks = [
    ...tracks,
    ...remotePreviewTracks,
  ];

  static const List<String> myTasteTrackIds = [
    'lunar_pulse',
    'neon_rain',
    'midnight_tram',
    'echo_void',
    'north_wind',
  ];

  static const List<VoidifyPlaylist> curatedPlaylists = [
    VoidifyPlaylist(
      id: 'for_you_night_shift',
      title: 'Ночная смена',
      subtitle: 'Глубокий эмбиент и тёплый lo-fi',
      trackIds: ['lunar_pulse', 'midnight_tram', 'echo_void'],
      section: PlaylistSection.forYou,
      coverSeed: 12,
      primaryHex: 0xFFA78BFA,
      secondaryHex: 0xFF1E1B4B,
    ),
    VoidifyPlaylist(
      id: 'for_you_glass_city',
      title: 'Стеклянный город',
      subtitle: 'Неоновые синтезаторы после полуночи',
      trackIds: ['neon_rain', 'north_wind', 'lunar_pulse'],
      section: PlaylistSection.forYou,
      coverSeed: 24,
      primaryHex: 0xFF67E8F9,
      secondaryHex: 0xFF082F49,
    ),
    VoidifyPlaylist(
      id: 'for_you_monochrome',
      title: 'Чёрно-белое кино',
      subtitle: 'Медленные клавиши и тишина',
      trackIds: ['midnight_tram', 'echo_void', 'north_wind'],
      section: PlaylistSection.forYou,
      coverSeed: 36,
      primaryHex: 0xFFD4D4D8,
      secondaryHex: 0xFF18181B,
    ),
    VoidifyPlaylist(
      id: 'discover_sub_zero',
      title: 'Нулевая орбита',
      subtitle: 'Новые оттенки дарк-эмбиента',
      trackIds: ['echo_void', 'lunar_pulse', 'north_wind'],
      section: PlaylistSection.discoveries,
      coverSeed: 48,
      primaryHex: 0xFFFB7185,
      secondaryHex: 0xFF3B0764,
    ),
    VoidifyPlaylist(
      id: 'discover_aurora',
      title: 'Холодное сияние',
      subtitle: 'Атмосферный чиллвейв',
      trackIds: ['north_wind', 'neon_rain', 'lunar_pulse'],
      section: PlaylistSection.discoveries,
      coverSeed: 60,
      primaryHex: 0xFF93C5FD,
      secondaryHex: 0xFF0F172A,
    ),
    VoidifyPlaylist(
      id: 'discover_vinyl_dust',
      title: 'Пыль на виниле',
      subtitle: 'Аналоговое тепло для фокуса',
      trackIds: ['midnight_tram', 'lunar_pulse', 'neon_rain'],
      section: PlaylistSection.discoveries,
      coverSeed: 72,
      primaryHex: 0xFFFCD34D,
      secondaryHex: 0xFF27170A,
    ),
  ];

  static List<AlbumSummary> get albums => [
        for (final t in tracks)
          AlbumSummary(
            title: t.album,
            artist: t.artist,
            genre: t.genre,
            year: 2026,
            trackIds: [t.id],
            coverSeed: t.coverSeed + 7,
            primaryHex: t.primaryHex,
            secondaryHex: t.secondaryHex,
          ),
      ];

  static List<ArtistSummary> get artists => [
        for (final t in tracks)
          ArtistSummary(
            name: t.artist,
            genre: t.genre,
            trackIds: [t.id],
            coverSeed: t.coverSeed + 19,
            primaryHex: t.primaryHex,
            secondaryHex: t.secondaryHex,
          ),
      ];

  static const List<Map<String, dynamic>> genres = [
    {'name': 'Ambient', 'color': 0xFFA78BFA, 'secondary': 0xFF1E1B4B},
    {'name': 'Synthwave', 'color': 0xFF67E8F9, 'secondary': 0xFF083344},
    {'name': 'Lo-Fi', 'color': 0xFFFCD34D, 'secondary': 0xFF451A03},
    {'name': 'Dark Ambient', 'color': 0xFFFB7185, 'secondary': 0xFF4C0519},
    {'name': 'Chillwave', 'color': 0xFF93C5FD, 'secondary': 0xFF172554},
    {'name': 'Downtempo', 'color': 0xFFC4B5FD, 'secondary': 0xFF1E1038},
  ];

  static Track? findTrackById(String id) {
    for (final track in allPlayableTracks) {
      if (track.id == id) return track;
    }
    return null;
  }

  static List<Track> resolveTracks(List<String> ids) {
    final result = <Track>[];
    for (final id in ids) {
      final track = findTrackById(id);
      if (track != null) result.add(track);
    }
    return result;
  }
}
