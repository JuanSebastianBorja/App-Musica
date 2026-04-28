import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/spotify_provider.dart';
import '../theme/app_theme.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SpotifyProvider>(context);
    if (provider.currentTrack == null) return const SizedBox.shrink();

    final track = provider.currentTrack;
    final album = track['album'] as Map<String, dynamic>?;
    final albumImages = album?['images'] as List?;
    final imageUrl = (albumImages != null && albumImages.isNotEmpty)
        ? albumImages[0]['url'] as String
        : '';
    final trackName = track['name'] as String? ?? '';
    final artists = track['artists'] as List?;
    final artistName = (artists != null && artists.isNotEmpty)
        ? artists[0]['name'] as String? ?? ''
        : '';

    final progress = provider.duration.inMilliseconds > 0
        ? (provider.position.inMilliseconds / provider.duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A2E), Color(0xFF0F3460)],
        ),
        border: Border(top: BorderSide(color: Color(0xFF2A2A4A), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 3,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                thumbColor: AppTheme.spotifyGreen,
                activeTrackColor: AppTheme.spotifyGreen,
                inactiveTrackColor: const Color(0xFF3A3A5A),
                overlayColor: AppTheme.spotifyGreen.withAlpha(40),
              ),
              child: Slider(
                value: progress,
                onChanged: (val) {
                  if (provider.duration.inMilliseconds > 0) {
                    final newPos = Duration(
                        milliseconds: (val * provider.duration.inMilliseconds).round());
                    provider.seekTo(newPos);
                  }
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorWidget: (ctx, url, err) => Image.asset(
                              'assets/img/noimage.png',
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover),
                        )
                      : Image.asset('assets/img/noimage.png',
                          width: 44, height: 44, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trackName,
                        style: const TextStyle(
                          color: AppTheme.textWhite,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        artistName,
                        style: const TextStyle(color: AppTheme.textGrey, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatDuration(provider.position)} / ${_formatDuration(provider.duration)}',
                        style: const TextStyle(
                          color: Color(0xFF6B6B8E),
                          fontSize: 10,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),

                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  icon: Icon(
                    provider.isLiked(track) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: provider.isLiked(track) ? AppTheme.spotifyGreen : AppTheme.textGrey,
                    size: 20,
                  ),
                  onPressed: () => provider.toggleLike(track),
                ),

                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  icon: const Icon(Icons.skip_previous_rounded, color: AppTheme.textWhite, size: 26),
                  onPressed: provider.playPrevious,
                ),

                GestureDetector(
                  onTap: () {
                    final url = track['preview_url'] as String?;
                    if (url != null) provider.playPause(url, track);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.spotifyGreen,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.spotifyGreen.withAlpha(80),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Icon(
                      provider.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.black,
                      size: 22,
                    ),
                  ),
                ),

                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  icon: const Icon(Icons.skip_next_rounded, color: AppTheme.textWhite, size: 26),
                  onPressed: provider.playNext,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
