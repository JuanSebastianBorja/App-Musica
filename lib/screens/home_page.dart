import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/spotify_provider.dart';
import '../widgets/custom_card.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/mini_player.dart';
import 'search_page.dart';
import 'library_page.dart';
import 'artist_page.dart';
import '../theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    _HomeContent(),
    SearchPage(),
    LibraryPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              backgroundColor: Colors.black,
              elevation: 0,
              selectedItemColor: AppTheme.textWhite,
              unselectedItemColor: AppTheme.textGrey,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              unselectedLabelStyle: const TextStyle(fontSize: 11),
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Inicio'),
                BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Buscar'),
                BottomNavigationBarItem(icon: Icon(Icons.library_music_rounded), label: 'Biblioteca'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final spotifyProvider = Provider.of<SpotifyProvider>(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3320), AppTheme.backgroundBlack],
          stops: [0.0, 0.45],
        ),
      ),
      child: SafeArea(
        child: spotifyProvider.isLoadingNewReleases
            ? const LoadingIndicator(text: 'Cargando Lanzamientos...')
            : RefreshIndicator(
                onRefresh: spotifyProvider.getNewReleases,
                color: AppTheme.spotifyGreen,
                backgroundColor: AppTheme.surfaceBlack,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Bienvenido',
                                  style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Nuevos Lanzamientos',
                                  style: TextStyle(
                                    color: AppTheme.textWhite,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.spotifyGreen.withAlpha(30),
                                border: Border.all(
                                    color: AppTheme.spotifyGreen.withAlpha(80), width: 1.5),
                              ),
                              child: const Icon(Icons.person_outline_rounded,
                                  color: AppTheme.spotifyGreen, size: 24),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 18,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final album = spotifyProvider.newReleases[index];
                            final images = album['images'] as List?;
                            final imageUrl = (images != null && images.isNotEmpty)
                                ? images[0]['url'] as String
                                : '';
                            final artists = album['artists'] as List?;
                            final artistData =
                                (artists != null && artists.isNotEmpty) ? artists[0] : null;
                            final artistName = artistData?['name'] as String? ?? 'Unknown';

                            return CustomCard(
                              title: album['name'] as String? ?? '',
                              subtitle: artistName,
                              imageUrl: imageUrl,
                              onTap: () {
                                if (artistData != null) {
                                  final fullArtistData = <String, dynamic>{
                                    ...artistData as Map<String, dynamic>,
                                    'images': images ?? [],
                                  };
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ArtistPage(artist: fullArtistData),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                          childCount: spotifyProvider.newReleases.length,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
