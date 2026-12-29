enum PlaylistSection { forYou, discoveries, recent, user }

class VoidifyPlaylist {
  const VoidifyPlaylist({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.trackIds,
    required this.section,
    required this.coverSeed,
    required this.primaryHex,
    required this.secondaryHex,
    this.isUserCreated = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<String> trackIds;
  final PlaylistSection section;
  final int coverSeed;
  final int primaryHex;
  final int secondaryHex;
  final bool isUserCreated;

  VoidifyPlaylist copyWith({
    String? id,
    String? title,
    String? subtitle,
    List<String>? trackIds,
    PlaylistSection? section,
    int? coverSeed,
    int? primaryHex,
    int? secondaryHex,
    bool? isUserCreated,
  }) {
    return VoidifyPlaylist(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      trackIds: trackIds ?? this.trackIds,
      section: section ?? this.section,
      coverSeed: coverSeed ?? this.coverSeed,
      primaryHex: primaryHex ?? this.primaryHex,
      secondaryHex: secondaryHex ?? this.secondaryHex,
      isUserCreated: isUserCreated ?? this.isUserCreated,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'trackIds': trackIds,
        'coverSeed': coverSeed,
        'primaryHex': primaryHex,
        'secondaryHex': secondaryHex,
      };

  factory VoidifyPlaylist.fromJson(Map<String, dynamic> json) {
    return VoidifyPlaylist(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: (json['subtitle'] as String?) ?? 'Пользовательский плейлист',
      trackIds: (json['trackIds'] as List<dynamic>).cast<String>(),
      section: PlaylistSection.user,
      coverSeed: (json['coverSeed'] as int?) ?? 42,
      primaryHex: (json['primaryHex'] as int?) ?? 0xFFA78BFA,
      secondaryHex: (json['secondaryHex'] as int?) ?? 0xFF312E81,
      isUserCreated: true,
    );
  }
}
