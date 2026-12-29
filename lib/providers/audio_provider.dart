import 'dart:async';
import 'dart:math';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../data/demo_catalog.dart';
import '../models/track.dart';
import 'library_provider.dart';

enum VoidifyRepeatMode { off, all, one }

class PlayerSnapshot {
  const PlayerSnapshot({
    this.queue = const [],
    this.currentIndex = 0,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = const Duration(seconds: 18),
    this.shuffleEnabled = false,
    this.repeatMode = VoidifyRepeatMode.all,
    this.activeContextTitle = 'Мой вкус',
    this.errorMessage,
  });

  final List<Track> queue;
  final int currentIndex;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final bool shuffleEnabled;
  final VoidifyRepeatMode repeatMode;
  final String activeContextTitle;
  final String? errorMessage;

  Track? get currentTrack {
    if (queue.isEmpty) return null;
    final safeIdx = currentIndex.clamp(0, queue.length - 1);
    return queue[safeIdx];
  }

  double get progress {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0.0;
    return (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  PlayerSnapshot copyWith({
    List<Track>? queue,
    int? currentIndex,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    bool? shuffleEnabled,
    VoidifyRepeatMode? repeatMode,
    String? activeContextTitle,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PlayerSnapshot(
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
      activeContextTitle: activeContextTitle ?? this.activeContextTitle,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final audioPlayerProvider =
    NotifierProvider<AudioPlayerNotifier, PlayerSnapshot>(
  AudioPlayerNotifier.new,
);

class AudioPlayerNotifier extends Notifier<PlayerSnapshot> {
  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _loadedCurrentSource = false;
  bool _initializing = false;
  bool _handlingCompletion = false;
  final Random _rng = Random();

  @override
  PlayerSnapshot build() {
    ref.onDispose(_disposePlayer);
    final initialTracks = DemoCatalog.tracks;
    return PlayerSnapshot(
      queue: initialTracks,
      currentIndex: 0,
      duration: initialTracks.first.duration,
      activeContextTitle: 'Мой вкус',
    );
  }

  Future<AudioPlayer?> _ensurePlayer() async {
    if (_player != null) return _player;
    if (_initializing) return null;
    _initializing = true;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      final player = AudioPlayer();
      _player = player;

      _subs.add(player.playerStateStream.listen((ps) {
        final playing = ps.playing;
        final loading = ps.processingState == ProcessingState.loading ||
            ps.processingState == ProcessingState.buffering;

        state = state.copyWith(isPlaying: playing, isLoading: loading);

        if (ps.processingState == ProcessingState.completed &&
            !_handlingCompletion) {
          _handlingCompletion = true;
          Future.microtask(() async {
            try {
              await _onTrackCompleted();
            } finally {
              _handlingCompletion = false;
            }
          });
        }
      }));

      _subs.add(player.positionStream.listen((pos) {
        state = state.copyWith(position: pos);
      }));

      _subs.add(player.durationStream.listen((dur) {
        if (dur != null && dur > Duration.zero) {
          state = state.copyWith(duration: dur);
        }
      }));

      return player;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Аудиодвижок недоступен на этом устройстве',
      );
      return null;
    } finally {
      _initializing = false;
    }
  }

  Future<void> _onTrackCompleted() async {
    if (state.repeatMode == VoidifyRepeatMode.one) {
      await seek(Duration.zero);
      await _player?.play();
      return;
    }
    if (state.queue.isEmpty) return;

    final isLast = state.currentIndex >= state.queue.length - 1;
    if (isLast && state.repeatMode == VoidifyRepeatMode.off && !state.shuffleEnabled) {
      await _player?.pause();
      await seek(Duration.zero);
      return;
    }
    await next();
  }

  Future<void> playQueue(
    List<Track> tracks, {
    int startIndex = 0,
    String contextTitle = 'Мой вкус',
  }) async {
    if (tracks.isEmpty) return;
    final safeIndex = startIndex.clamp(0, tracks.length - 1);
    final track = tracks[safeIndex];

    state = state.copyWith(
      queue: List<Track>.unmodifiable(tracks),
      currentIndex: safeIndex,
      position: Duration.zero,
      duration: track.duration,
      isLoading: true,
      activeContextTitle: contextTitle,
      clearError: true,
    );
    _loadedCurrentSource = false;

    await _loadAndPlay(track);
  }

  Future<void> playTrack(
    Track track, {
    List<Track>? queue,
    String contextTitle = 'Сейчас играет',
  }) async {
    final targetQueue = queue ?? DemoCatalog.allPlayableTracks;
    final idx = targetQueue.indexWhere((t) => t.id == track.id);
    if (idx >= 0) {
      await playQueue(targetQueue, startIndex: idx, contextTitle: contextTitle);
    } else {
      await playQueue([track, ...targetQueue], startIndex: 0, contextTitle: contextTitle);
    }
  }

  Future<void> togglePlayPause() async {
    final track = state.currentTrack;
    if (track == null) return;

    if (!_loadedCurrentSource) {
      await _loadAndPlay(track);
      return;
    }

    final player = await _ensurePlayer();
    if (player == null) return;

    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  Future<void> _loadAndPlay(Track track) async {
    final player = await _ensurePlayer();
    if (player == null) return;

    try {
      state = state.copyWith(isLoading: true, clearError: true);
      await player.setAsset(track.assetPath);
      _loadedCurrentSource = true;
      final measured = player.duration ?? track.duration;
      state = state.copyWith(
        duration: measured,
        position: Duration.zero,
        isLoading: false,
      );
      unawaited(ref.read(libraryProvider.notifier).recordPlay(track.id));
      await player.play();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        errorMessage: 'Не удалось воспроизвести «${track.title}»',
      );
    }
  }

  Future<void> next() async {
    if (state.queue.isEmpty) return;
    int nextIndex;
    if (state.shuffleEnabled && state.queue.length > 1) {
      do {
        nextIndex = _rng.nextInt(state.queue.length);
      } while (nextIndex == state.currentIndex);
    } else {
      nextIndex = (state.currentIndex + 1) % state.queue.length;
    }
    await playQueue(
      state.queue,
      startIndex: nextIndex,
      contextTitle: state.activeContextTitle,
    );
  }

  Future<void> previous() async {
    if (state.queue.isEmpty) return;
    if (state.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    final prevIndex = (state.currentIndex - 1 + state.queue.length) % state.queue.length;
    await playQueue(
      state.queue,
      startIndex: prevIndex,
      contextTitle: state.activeContextTitle,
    );
  }

  Future<void> seek(Duration position) async {
    final maxDur = state.duration;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (position > maxDur ? maxDur : position);
    state = state.copyWith(position: clamped);
    try {
      await _player?.seek(clamped);
    } catch (_) {}
  }

  void toggleShuffle() {
    state = state.copyWith(shuffleEnabled: !state.shuffleEnabled);
  }

  void cycleRepeatMode() {
    final nextMode = switch (state.repeatMode) {
      VoidifyRepeatMode.off => VoidifyRepeatMode.all,
      VoidifyRepeatMode.all => VoidifyRepeatMode.one,
      VoidifyRepeatMode.one => VoidifyRepeatMode.off,
    };
    state = state.copyWith(repeatMode: nextMode);
  }

  void _disposePlayer() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    _player?.dispose();
    _player = null;
  }
}

String formatDuration(Duration d) {
  final totalSeconds = d.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
