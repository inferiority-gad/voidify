import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/track.dart';

final selectedTabProvider =
    NotifierProvider<SelectedTabNotifier, int>(SelectedTabNotifier.new);

class SelectedTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    state = index.clamp(0, 3);
  }
}

enum SearchFilter {
  all('Всё'),
  tracks('Треки'),
  artists('Исполнители'),
  albums('Альбомы'),
  playlists('Плейлисты');

  const SearchFilter(this.label);
  final String label;
}

class SearchState {
  const SearchState({
    this.query = '',
    this.source = TrackSource.local,
    this.filter = SearchFilter.all,
    this.selectedGenre,
    this.recentQueries = const ['Ambient', 'Ночной дождь', 'Lo-Fi'],
  });

  final String query;
  final TrackSource source;
  final SearchFilter filter;
  final String? selectedGenre;
  final List<String> recentQueries;

  SearchState copyWith({
    String? query,
    TrackSource? source,
    SearchFilter? filter,
    String? selectedGenre,
    bool clearGenre = false,
    List<String>? recentQueries,
  }) {
    return SearchState(
      query: query ?? this.query,
      source: source ?? this.source,
      filter: filter ?? this.filter,
      selectedGenre: clearGenre ? null : (selectedGenre ?? this.selectedGenre),
      recentQueries: recentQueries ?? this.recentQueries,
    );
  }
}

final searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);

class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() => const SearchState();

  void setQuery(String query) {
    state = state.copyWith(query: query, clearGenre: query.isNotEmpty);
  }

  void setSource(TrackSource source) {
    state = state.copyWith(source: source);
  }

  void setFilter(SearchFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void selectGenre(String? genre) {
    if (genre == state.selectedGenre) {
      state = state.copyWith(clearGenre: true);
    } else {
      state = state.copyWith(selectedGenre: genre, query: '');
    }
  }

  void commitQuery(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    final next = [
      trimmed,
      ...state.recentQueries.where((q) => q.toLowerCase() != trimmed.toLowerCase()),
    ].take(6).toList();
    state = state.copyWith(query: trimmed, recentQueries: next, clearGenre: true);
  }

  void clear() {
    state = state.copyWith(query: '', clearGenre: true);
  }
}
