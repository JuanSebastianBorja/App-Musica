import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/spotify_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/track_tile.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  final List<Map<String, dynamic>> _categories = const [
    {'icon': Icons.favorite_rounded, 'label': 'Canciones que te gustan', 'color': Color(0xFF5038A0)},
    {'icon': Icons.album_rounded, 'label': 'Álbumes guardados', 'color': Color(0xFF1E3264)},
    {'icon': Icons.podcasts_rounded, 'label': 'Podcasts', 'color': Color(0xFF148A08)},
    {'icon': Icons.person_rounded, 'label': 'Artistas seguidos', 'color': Color(0xFFAF2896)},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.backgroundBlack,
      child: SafeArea(
        child: Consumer<SpotifyProvider>(
          builder: (context, provider, child) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tu Biblioteca',
                          style: TextStyle(
                            color: AppTheme.textWhite,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.surfaceBlack,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.add_rounded, color: AppTheme.textWhite),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Crear playlist próximamente')),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _categories.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.8,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemBuilder: (context, index) {
                        final item = _categories[index];
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${item['label']} — próximamente'),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.cardBlack,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: double.infinity,
                                    decoration: BoxDecoration(
                                      color: item['color'] as Color,
                                      borderRadius:
                                          const BorderRadius.horizontal(left: Radius.circular(8)),
                                    ),
                                    child: Icon(item['icon'] as IconData,
                                        color: Colors.white, size: 22),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item['label'] as String,
                                      style: const TextStyle(
                                        color: AppTheme.textWhite,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Canciones que te gustan',
                            style: TextStyle(
                              color: AppTheme.textWhite,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${provider.likedTracks.length} canciones',
                          style: const TextStyle(color: AppTheme.textGrey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                if (provider.likedTracks.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40.0),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.music_note_rounded, color: AppTheme.textGrey, size: 48),
                            SizedBox(height: 12),
                            Text(
                              'Aún no has guardado canciones',
                              style: TextStyle(
                                  color: AppTheme.textWhite,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Ve al perfil de un artista y dale like ❤️',
                              style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return TrackTile(
                          track: provider.likedTracks[index],
                          queue: provider.likedTracks,
                        );
                      },
                      childCount: provider.likedTracks.length,
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 30)),
              ],
            );
          },
        ),
      ),
    );
  }
}
