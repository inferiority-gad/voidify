import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/playlist.dart';

const _kFavoriteIds = 'voidify.favorite_ids';
const _kRecentIds = 'voidify.recent_ids';
const _kUserPlaylists = 'voidify.user_playlists';
const _kPlayCount = 'voidify.play_count';

class LibraryState {
  const LibraryState({
    this.favoriteIds = const {'lunar_pulse', 'neon_rain'},
    this.recentTrackIds = const ['lunar_pulse', 'midnight_tram', 'neon_rain'],
    this.userPlaylists = const [
      VoidifyPlaylist(
        id: 'user_night_drive',
        title: 'Поздняя дорога',
        subtitle: 'Свой микс для ночи',
        trackIds: ['neon_rain', 'north_wind', 'lunar_pulse'],
        section: PlaylistSection.user,
        coverSeed: 91,
        primaryHex: 0xFFA78BFA,
        secondaryHex: 0xFF1E1B4B,
        isUserCreated: true,
      ),
    ],
    this.totalPlays = 12,
  });

  final Set<String> favoriteIds;
  final List<String> recentTrackIds;
  final List<VoidifyPlaylist> userPlaylists;
  final int totalPlays;

  bool isFavorite(String trackId) => favoriteIds.contains(trackId);

  LibraryState copyWith({
    Set<String>? favoriteIds,
    List<String>? recentTrackIds,
    List<VoidifyPlaylist>? userPlaylists,
    int? totalPlays,
  }) {
    return LibraryState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      recentTrackIds: recentTrackIds ?? this.recentTrackIds,
      userPlaylists: userPlaylists ?? this.userPlaylists,
      totalPlays: totalPlays ?? this.totalPlays,
    );
  }
}

final libraryProvider =
    NotifierProvider<LibraryNotifier, LibraryState>(LibraryNotifier.new);

class LibraryNotifier extends Notifier<LibraryState> {
  SharedPreferences? _prefs;

  @override
  LibraryState build() {
    Future.microtask(_load);
    return const LibraryState();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;

      final favs = prefs.getStringList(_kFavoriteIds);
      final recents = prefs.getStringList(_kRecentIds);
      final rawPlaylists = prefs.getString(_kUserPlaylists);
      final plays = prefs.getInt(_kPlayCount);

      List<VoidifyPlaylist>? decoded;
      if (rawPlaylists != null && rawPlaylists.isNotEmpty) {
        final list = jsonDecode(rawPlaylists) as List<dynamic>;
        decoded = list
            .map((e) => VoidifyPlaylist.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      state = state.copyWith(
        favoriteIds: favs?.toSet(),
        recentTrackIds: recents,
        userPlaylists: decoded,
        totalPlays: plays,
      );
    } catch (_) {}
  }

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> toggleFavorite(String trackId) async {
    final next = Set<String>.from(state.favoriteIds);
    if (next.contains(trackId)) {
      next.remove(trackId);
    } else {
      next.add(trackId);
    }
    state = state.copyWith(favoriteIds: next);
    try {
      await _ensurePrefs();
      await _prefs?.setStringList(_kFavoriteIds, next.toList());
    } catch (_) {}
  }

  Future<void> recordPlay(String trackId) async {
    final nextRecents = <String>[
      trackId,
      ...state.recentTrackIds.where((id) => id != trackId),
    ].take(12).toList();
    final nextPlays = state.totalPlays + 1;
    state = state.copyWith(recentTrackIds: nextRecents, totalPlays: nextPlays);
    try {
      await _ensurePrefs();
      await _prefs?.setStringList(_kRecentIds, nextRecents);
      await _prefs?.setInt(_kPlayCount, nextPlays);
    } catch (_) {}
  }

  Future<VoidifyPlaylist> createPlaylist({
    required String title,
    String subtitle = 'Пользовательский плейлист',
    List<String> trackIds = const [],
    int primaryHex = 0xFFA78BFA,
    int secondaryHex = 0xFF1E1B4B,
  }) async {
    final id = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final playlist = VoidifyPlaylist(
      id: id,
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? 'Пользовательский плейлист' : subtitle.trim(),
      trackIds: trackIds,
      section: PlaylistSection.user,
      coverSeed: id.hashCode.abs() % 999,
      primaryHex: primaryHex,
      secondaryHex: secondaryHex,
      isUserCreated: true,
    );
    final next = [playlist, ...state.userPlaylists];
    state = state.copyWith(userPlaylists: next);
    await _persistPlaylists(next);
    return playlist;
  }

  Future<void> deletePlaylist(String playlistId) async {
    final next = state.userPlaylists.where((p) => p.id != playlistId).toList();
    state = state.copyWith(userPlaylists: next);
    await _persistPlaylists(next);
  }

  Future<void> addTrackToPlaylist(String playlistId, String trackId) async {
    final next = state.userPlaylists.map((p) {
      if (p.id != playlistId) return p;
      if (p.trackIds.contains(trackId)) return p;
      return p.copyWith(trackIds: [...p.trackIds, trackId]);
    }).toList();
    state = state.copyWith(userPlaylists: next);
    await _persistPlaylists(next);
  }

  Future<void> removeTrackFromPlaylist(String playlistId, String trackId) async {
    final next = state.userPlaylists.map((p) {
      if (p.id != playlistId) return p;
      return p.copyWith(
        trackIds: p.trackIds.where((id) => id != trackId).toList(),
      );
    }).toList();
    state = state.copyWith(userPlaylists: next);
    await _persistPlaylists(next);
  }

  Future<void> _persistPlaylists(List<VoidifyPlaylist> list) async {
    try {
      await _ensurePrefs();
      final encoded = jsonEncode(list.map((p) => p.toJson()).toList());
      await _prefs?.setString(_kUserPlaylists, encoded);
    } catch (_) {}
  }
}
