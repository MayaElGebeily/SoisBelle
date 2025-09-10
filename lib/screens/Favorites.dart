import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/youtube_service.dart';
import '../providers/favorite_provider.dart';
import 'VideoPlayerScreen.dart';

class FavoritesScreen extends StatelessWidget {
  FavoritesScreen({super.key, required this.isPremium});
  final bool isPremium;
  final YoutubeService _youtubeService = YoutubeService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: AppBar(
          backgroundColor: const Color(0xFFE574BC),
          title: Row(
            children: [
              Text("Favorites", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
      body: Consumer<FavoriteProvider>(
        builder: (context, favoriteProvider, child) {
          final favoriteIds = favoriteProvider.favoriteVideoIds.toList();

          if (favoriteIds.isEmpty) {
            return const Center(child: Text("No favorite videos yet."));
          }

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: Future.wait(
              favoriteIds.map((id) async {
                final details = await _youtubeService.fetchVideoDetails(id);
                return {
                  'videoId': id,
                  'title': details['title'],
                  'thumbnail': details['thumbnailUrl'],
                };
              }),
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final videos = snapshot.data ?? [];

              return ListView.builder(
                itemCount: videos.length,
                itemBuilder: (context, index) {
                  final video = videos[index];

                  final thumbnail = video['thumbnail'] ?? '';
                  final title = video['title'] ?? 'Untitled';
                  final videoId = video['videoId'];

                  return ListTile(
                    leading: thumbnail.isNotEmpty
                        ? Image.network(thumbnail)
                        : const Icon(Icons.image_not_supported),
                    title: Text(title),
                    onTap: videoId != null
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    VideoPlayerScreen(
                                      videoId: videoId,
                                      isPremium: isPremium,
                                    ),
                              ),
                            );
                          }
                        : null, // disables tap if videoId is missing
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
