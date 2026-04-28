import 'dart:convert';
import 'package:http/http.dart' as http;

class DeezerService {
  static const String _base = 'https://api.deezer.com';

  Future<List<dynamic>> getNewReleases() async {
    final url = Uri.parse('$_base/chart/0/albums?limit=20');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final decoded = json.decode(resp.body) as Map<String, dynamic>;
      final data = decoded['data'] as List? ?? [];
      return data.map((album) {
        final art = album['artist'] as Map<String, dynamic>?;
        final coverBig = album['cover_big'] as String? ?? '';
        final coverMedium = album['cover_medium'] as String? ?? '';
        final coverSmall = album['cover_small'] as String? ?? '';
        return {
          'id': album['id'],
          'name': album['title'] ?? '',
          'images': [
            {'url': coverBig},
            {'url': coverMedium},
            {'url': coverSmall},
          ],
          'artists': [
            {
              'id': art?['id'],
              'name': art?['name'] ?? '',
              'images': [
                {'url': art?['picture_big'] ?? ''}
              ]
            }
          ]
        };
      }).toList();
    }
    return [];
  }

  Future<List<dynamic>> getArtistas(String termino) async {
    if (termino.isEmpty) return [];
    final q = Uri.encodeComponent(termino);
    final url = Uri.parse('$_base/search/artist?q=$q');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final decoded = json.decode(resp.body) as Map<String, dynamic>;
      final data = decoded['data'] as List? ?? [];
      return data.map((a) {
        return {
          'id': a['id'],
          'name': a['name'] ?? '',
          'images': [
            {'url': a['picture_big'] ?? a['picture_medium'] ?? a['picture_small'] ?? ''}
          ],
          'followers': {'total': a['nb_fan'] ?? 0},
          'genres': [],
        };
      }).toList();
    }
    return [];
  }

  Future<List<dynamic>> getTopTracks(String artistName, {String? artistId}) async {
    if ((artistName.isEmpty) && (artistId == null || artistId.isEmpty)) return [];

    Future<List<dynamic>> fetchBySearch() async {
      final q = Uri.encodeComponent(artistName);
      final url = Uri.parse('$_base/search/track?q=$q');
      final resp = await http.get(url);
      if (resp.statusCode == 200) {
        final decoded = json.decode(resp.body) as Map<String, dynamic>;
        final items = (decoded['data'] as List? ?? []).toList();
        items.sort((l, r) {
          final li = (l['rank'] as int?) ?? 0;
          final ri = (r['rank'] as int?) ?? 0;
          return ri.compareTo(li);
        });
        return items.take(10).map(_mapTrack).toList();
      }
      return [];
    }

    if (artistId != null && artistId.isNotEmpty) {
      final url = Uri.parse('$_base/artist/$artistId/top?limit=10');
      final resp = await http.get(url);
      if (resp.statusCode == 200) {
        final decoded = json.decode(resp.body) as Map<String, dynamic>;
        final items = (decoded['data'] as List? ?? []).toList();
        if (items.isNotEmpty) return items.map(_mapTrack).toList();
      }
    }

    return fetchBySearch();
  }

  Map<String, dynamic> _mapTrack(dynamic t) {
    final track = t as Map<String, dynamic>;
    final album = track['album'] as Map<String, dynamic>?;
    final artist = track['artist'] as Map<String, dynamic>?;
    final coverBig = album?['cover_big'] as String? ?? '';
    return {
      'id': track['id'],
      'name': track['title'] ?? '',
      'preview_url': track['preview'] ?? '',
      'popularity': ((track['rank'] as int?) ?? 0) ~/ 1000,
      'album': {
        'id': album?['id'],
        'name': album?['title'] ?? '',
        'images': [
          {'url': coverBig},
        ],
      },
      'artists': [
        {
          'id': artist?['id'],
          'name': artist?['name'] ?? '',
        }
      ],
    };
  }
}
