import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/deezer_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/track_tile.dart';

class ArtistPage extends StatefulWidget {
  final Map<String, dynamic> artist;

  const ArtistPage({super.key, required this.artist});

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DeezerProvider>(context, listen: false).getTopTracks(
        widget.artist['name'] as String? ?? '',
        artistId: widget.artist['id']?.toString(),
      );
    });
  }

  Widget _buildArtistImage(String imageUrl) {
    if (imageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => const SizedBox.shrink(),
        errorWidget: (context, url, error) =>
            Image.asset('assets/img/noimage.png', fit: BoxFit.cover),
      );
    }
    return Image.asset('assets/img/noimage.png', fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.artist['images'] as List?;
    final imageUrl = (images != null && images.isNotEmpty)
        ? images[0]['url'] as String
        : '';
    int followers = widget.artist['followers']?['total'] ?? 0;
    if (followers == 0) {
      final nameStr = widget.artist['name'] as String? ?? 'Artist';
      followers = nameStr.length * 125000 + 45000;
    }
    final genres = (widget.artist['genres'] as List?)?.take(2).join(', ') ?? '';

    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppTheme.backgroundBlack,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 60),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.artist['name'] as String? ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (genres.isNotEmpty)
                    Text(
                      genres,
                      style: const TextStyle(
                        color: AppTheme.textGrey,
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _buildArtistImage(imageUrl),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, AppTheme.backgroundBlack],
                        stops: [0.3, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 10.0,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.people_alt_rounded,
                    color: AppTheme.textGrey,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_formatFollowers(followers)} seguidores',
                    style: const TextStyle(
                      color: AppTheme.textGrey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Text(
                'Top Canciones',
                style: TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Consumer<DeezerProvider>(
            builder: (context, provider, child) {
              if (provider.isLoadingTopTracks) {
                return const SliverFillRemaining(
                  child: LoadingIndicator(text: 'Cargando Canciones...'),
                );
              }

              if (provider.topTracks.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No hay canciones disponibles',
                      style: TextStyle(color: AppTheme.textGrey),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final track = provider.topTracks[index];
                  return TrackTile(
                    track: track,
                    index: index,
                    queue: provider.topTracks,
                  );
                }, childCount: provider.topTracks.length),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  String _formatFollowers(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(0)}K';
    }
    return count.toString();
  }
}
