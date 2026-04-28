import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/deezer_service.dart';

class DeezerProvider extends ChangeNotifier {
  final DeezerService _deezerService = DeezerService();
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<dynamic> newReleases = [];
  List<dynamic> searchResults = [];
  List<dynamic> topTracks = [];
  List<dynamic> likedTracks = [];

  bool isLoadingNewReleases = false;
  bool isLoadingSearch = false;
  bool isLoadingTopTracks = false;

  dynamic currentTrack;
  String currentlyPlayingUrl = '';
  bool isPlaying = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  List<dynamic> _queue = [];
  int _queueIndex = -1;

  DeezerProvider() {
    getNewReleases();
    _audioPlayer.onPlayerComplete.listen((_) => playNext());
    _audioPlayer.onPositionChanged.listen((pos) {
      position = pos;
      notifyListeners();
    });
    _audioPlayer.onDurationChanged.listen((dur) {
      duration = dur;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> getNewReleases() async {
    isLoadingNewReleases = true;
    notifyListeners();
    try {
      newReleases = await _deezerService.getNewReleases();
    } catch (_) {}
    isLoadingNewReleases = false;
    notifyListeners();
  }

  Future<void> searchArtists(String term) async {
    if (term.isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }
    isLoadingSearch = true;
    notifyListeners();
    try {
      searchResults = await _deezerService.getArtistas(term);
    } catch (_) {}
    isLoadingSearch = false;
    notifyListeners();
  }

  Future<void> getTopTracks(String artistName, {String? artistId}) async {
    isLoadingTopTracks = true;
    topTracks = [];
    notifyListeners();
    try {
      topTracks = await _deezerService.getTopTracks(
        artistName,
        artistId: artistId,
      );
    } catch (_) {}
    isLoadingTopTracks = false;
    notifyListeners();
  }

  Future<void> playTrack(dynamic track, {List<dynamic>? queue}) async {
    if (queue != null) {
      _queue = queue;
      _queueIndex = queue.indexWhere((t) => t['id'] == track['id']);
    }
    final url = track['preview_url'] as String?;
    if (url == null || url.isEmpty) return;

    try {
      await _audioPlayer.play(UrlSource(url));
      currentTrack = track;
      currentlyPlayingUrl = url;
      isPlaying = true;
      position = Duration.zero;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> playPause(
    String url,
    dynamic track, {
    List<dynamic>? queue,
  }) async {
    try {
      if (currentlyPlayingUrl == url) {
        if (isPlaying) {
          await _audioPlayer.pause();
          isPlaying = false;
        } else {
          await _audioPlayer.resume();
          isPlaying = true;
        }
        notifyListeners();
      } else {
        await playTrack(track, queue: queue);
      }
    } catch (_) {}
  }

  Future<void> playNext() async {
    if (_queue.isEmpty) {
      isPlaying = false;
      currentlyPlayingUrl = '';
      currentTrack = null;
      notifyListeners();
      return;
    }
    _queueIndex = (_queueIndex + 1) % _queue.length;
    await playTrack(_queue[_queueIndex]);
  }

  Future<void> playPrevious() async {
    if (_queue.isEmpty) return;
    _queueIndex = (_queueIndex - 1 + _queue.length) % _queue.length;
    await playTrack(_queue[_queueIndex]);
  }

  Future<void> seekTo(Duration pos) async {
    await _audioPlayer.seek(pos);
    position = pos;
    notifyListeners();
  }

  bool isLiked(dynamic track) => likedTracks.any((t) => t['id'] == track['id']);

  void toggleLike(dynamic track) {
    if (isLiked(track)) {
      likedTracks.removeWhere((t) => t['id'] == track['id']);
    } else {
      likedTracks.insert(0, track);
    }
    notifyListeners();
  }
}
