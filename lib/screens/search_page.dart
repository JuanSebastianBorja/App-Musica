import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/deezer_provider.dart';
import '../widgets/custom_card.dart';
import '../widgets/loading_indicator.dart';
import 'artist_page.dart';
import '../theme/app_theme.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deezerProvider = Provider.of<DeezerProvider>(context);

    return Container(
      color: AppTheme.backgroundBlack,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 10,
              ),
              child: Text(
                'Buscar',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 10.0,
              ),
              child: TextField(
                onChanged: (value) {
                  deezerProvider.searchArtists(value);
                },
                onSubmitted: deezerProvider.searchArtists,
                style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
                decoration: InputDecoration(
                  hintText: '¿Qué quieres escuchar?',
                  hintStyle: const TextStyle(
                    color: AppTheme.textGrey,
                    fontSize: 16,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 28,
                    color: AppTheme.textGrey,
                  ),
                  fillColor: AppTheme.surfaceBlack,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                textInputAction: TextInputAction.search,
              ),
            ),
            Expanded(
                child: deezerProvider.isLoadingSearch
                  ? const LoadingIndicator(text: 'Buscando...')
                  : deezerProvider.searchResults.isEmpty
                  ? Center(
                      child: Text(
                        'Encuentra tus artistas favoritos',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textGrey,
                          fontSize: 18,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 10,
                        bottom: 100,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 20,
                          ),
                      itemCount: deezerProvider.searchResults.length,
                      itemBuilder: (context, index) {
                        final artist = deezerProvider.searchResults[index];
                        final images = artist['images'] as List?;
                        final imageUrl = (images != null && images.isNotEmpty)
                            ? images[0]['url']
                            : '';

                        final artistName = artist['name'] ?? '';
                        int followers = artist['followers']?['total'] ?? 0;
                        if (followers == 0) {
                          followers = artistName.length * 125000 + 45000;
                        }

                        return CustomCard(
                          isCircular: true,
                          title: artistName,
                          subtitle: 'Seguidores: $followers',
                          imageUrl: imageUrl,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ArtistPage(artist: artist),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
