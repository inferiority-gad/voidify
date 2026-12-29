enum TrackSource {
  local('Локальные файлы', 'Local'),
  youtube('YouTube', 'YouTube'),
  soundcloud('SoundCloud', 'SoundCloud');

  const TrackSource(this.label, this.shortLabel);
  final String label;
  final String shortLabel;
}

class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.genre,
    required this.duration,
    required this.source,
    required this.assetPath,
    required this.coverSeed,
    required this.primaryHex,
    required this.secondaryHex,
    this.isDownloaded = true,
    this.bpm,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final Duration duration;
  final TrackSource source;
  final String assetPath;
  final int coverSeed;
  final int primaryHex;
  final int secondaryHex;
  final bool isDownloaded;
  final int? bpm;
}

class AlbumSummary {
  const AlbumSummary({
    required this.title,
    required this.artist,
    required this.genre,
    required this.year,
    required this.trackIds,
    required this.coverSeed,
    required this.primaryHex,
    required this.secondaryHex,
  });

  final String title;
  final String artist;
  final String genre;
  final int year;
  final List<String> trackIds;
  final int coverSeed;
  final int primaryHex;
  final int secondaryHex;
}

class ArtistSummary {
  const ArtistSummary({
    required this.name,
    required this.genre,
    required this.trackIds,
    required this.coverSeed,
    required this.primaryHex,
    required this.secondaryHex,
  });

  final String name;
  final String genre;
  final List<String> trackIds;
  final int coverSeed;
  final int primaryHex;
  final int secondaryHex;
}
