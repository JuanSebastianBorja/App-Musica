import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class SpotifyService {
  String _token = '';

  Future<void> _getToken() async {
    final bytes = utf8.encode('${Constants.clientId}:${Constants.clientSecret}');
    final base64Str = base64.encode(bytes);

    final url = Uri.parse('https://accounts.spotify.com/api/token');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Basic $base64Str',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'grant_type': 'client_credentials'},
    );

    if (response.statusCode == 200) {
      _token = json.decode(response.body)['access_token'];
    } else {
      throw Exception('Failed to get Spotify token');
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    if (_token.isEmpty) await _getToken();
    return {'Authorization': 'Bearer $_token'};
  }

  Future<List<dynamic>> getNewReleases() async {
    final headers = await _getHeaders();
    final url = Uri.parse('${Constants.baseUrl}/search?q=year:2026&type=album');
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 401) {
      await _getToken();
      return getNewReleases();
    } else if (response.statusCode == 200) {
      return json.decode(response.body)['albums']['items'];
    }
    return [];
  }

  Future<List<dynamic>> getArtistas(String termino) async {
    if (termino.isEmpty) return [];
    final headers = await _getHeaders();
    final query = Uri.encodeComponent(termino);
    final url = Uri.parse('${Constants.baseUrl}/search?q=$query&type=artist');
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 401) {
      await _getToken();
      return getArtistas(termino);
    } else if (response.statusCode == 200) {
      return json.decode(response.body)['artists']['items'];
    }
    return [];
  }

  Future<List<dynamic>> getTopTracks(String artistName) async {
    if (artistName.isEmpty) return [];
    final headers = await _getHeaders();
    final query = Uri.encodeComponent(artistName);
    final url = Uri.parse('${Constants.baseUrl}/search?q=$query&type=track');
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 401) {
      await _getToken();
      return getTopTracks(artistName);
    } else if (response.statusCode == 200) {
      final tracks = json.decode(response.body)['tracks']['items'] as List;
      const fallbacks = [
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
        'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
      ];
      for (var i = 0; i < tracks.length; i++) {
        tracks[i]['preview_url'] ??= fallbacks[i % fallbacks.length];
      }
      return tracks;
    }
    return [];
  }
}
