import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/spotify_provider.dart';
import '../theme/app_theme.dart';

class TrackTile extends StatelessWidget {
  final dynamic track;
  final int? index;
  final List<dynamic>? queue;

  const TrackTile({super.key, required this.track, this.index, this.queue});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SpotifyProvider>(context);

    final album = track['album'] as Map<String, dynamic>?;
    final albumImages = album?['images'] as List?;
    final trackImageUrl =
        (albumImages != null && albumImages.isNotEmpty) ? albumImages[0]['url'] as String : '';
    final previewUrl = track['preview_url'] as String?;

    final isPlayingThis = provider.currentlyPlayingUrl == previewUrl && previewUrl != null;
    final isCurrentlyPlaying = isPlayingThis && provider.isPlaying;

    final trackName = track['name'] as String? ?? 'Desconocida';
    final albumName = album?['name'] as String? ?? '';
    final popularity = track['popularity'] as int? ?? 0;
    final isLiked = provider.isLiked(track);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isPlayingThis ? AppTheme.spotifyGreen.withAlpha(20) : AppTheme.cardBlack,
          borderRadius: BorderRadius.circular(12),
          border: isPlayingThis
              ? Border.all(color: AppTheme.spotifyGreen.withAlpha(80), width: 1)
              : null,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          leading: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: trackImageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: trackImageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorWidget: (ctx, url, err) => Image.asset(
                          'assets/img/noimage.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        'assets/img/noimage.png',
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
              ),
              if (index != null)
                Positioned(
                  top: 2,
                  left: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(160),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${index! + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          title: Text(
            trackName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isPlayingThis ? AppTheme.spotifyGreen : AppTheme.textWhite,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                albumName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: popularity / 100,
                  backgroundColor: AppTheme.surfaceBlack,
                  color: isPlayingThis ? AppTheme.spotifyGreen : AppTheme.textGrey,
                  minHeight: 3,
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: Icon(
                  isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isLiked ? AppTheme.spotifyGreen : AppTheme.textGrey,
                  size: 22,
                ),
                onPressed: () => provider.toggleLike(track),
              ),
              if (previewUrl != null)
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  iconSize: 40,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isCurrentlyPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_fill_rounded,
                      key: ValueKey(isCurrentlyPlaying),
                      color: AppTheme.spotifyGreen,
                    ),
                  ),
                  onPressed: () => provider.playPause(previewUrl, track, queue: queue),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: Icon(Icons.music_off_rounded, color: AppTheme.textGrey, size: 28),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
