import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../models/comments.dart';
import '../providers/favorite_provider.dart';
import '../services/youtube_service.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoId;
  final String? localPath;
  final bool isPremium;

  const VideoPlayerScreen({
    super.key,
    required this.videoId,
    this.localPath,
    required this.isPremium,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late YoutubePlayerController _controller;
  final YoutubeService _youtubeService = YoutubeService();

  String? description;
  String? likeCount;
  List<Comments> comments = [];

  bool _isDownloading = false;
  String? _downloadedPath;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );
    loadVideoData();
  }

  Future<void> loadVideoData() async {
    try {
      final videoDetails =
      await _youtubeService.fetchVideoDetails(widget.videoId);
      final videoComments =
      await _youtubeService.fetchComments(widget.videoId, 10);

      setState(() {
        description = videoDetails['description'];
        likeCount = videoDetails['likeCount'];
        comments = videoComments.cast<Comments>();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error loading video data: $e');
      }
    }
  }

  Future<String> downloadVideo(String videoUrl, String videoId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = "${dir.path}/$videoId.mp4";

      Dio dio = Dio();
      await dio.download(videoUrl, filePath);

      return filePath; // local path of saved video
    } catch (e) {
      throw Exception("Error downloading video: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favoriteProvider = Provider.of<FavoriteProvider>(context);
    final isFavorite = favoriteProvider.isFavorite(widget.videoId);

    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressColors: const ProgressBarColors(
          playedColor: Colors.pinkAccent,
          handleColor: Colors.pinkAccent,
          backgroundColor: Colors.grey,
        ),
      ),
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Now Playing'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                player,
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        favoriteProvider.toggleFavorite(widget.videoId);
                      },
                    ),
                  ],
                ),
                if (widget.isPremium) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isDownloading
                        ? null
                        : () async {
                      setState(() => _isDownloading = true);
                      try {
                        // you must pass both arguments explicitly
                        final url = "https://www.youtube.com/watch?v=${widget.videoId}";
                        final path = await downloadVideo(url, widget.videoId);

                        setState(() => _downloadedPath = path);
                      } catch (e) {
                        if (kDebugMode) {
                          print("Download error: $e");
                        }
                      } finally {
                        setState(() => _isDownloading = false);
                      }
                    },
                    icon: _isDownloading
                        ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.download),
                    label: Text(_isDownloading ? "Downloading..." : "Download"),
                  ),
                  if (_downloadedPath != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Saved at: $_downloadedPath",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ]
                ],
                if (description != null) ...[
                  const SizedBox(height: 10),
                  Text(description!, style: const TextStyle(fontSize: 16)),
                ],
                if (likeCount != null) ...[
                  const SizedBox(height: 10),
                  Text("Likes: $likeCount"),
                ],
                const SizedBox(height: 20),
                if (comments.isNotEmpty) ...[
                  const Text("Comments",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ...comments.map((c) => ListTile(
                    leading: CircleAvatar(
                      backgroundImage:
                      NetworkImage(c.authorProfileImageUrl),
                    ),
                    title: Text(c.authorDisplayName),
                    subtitle: Text(c.publishedAt.toString()),
                    trailing: Text('👍 ${c.likeCount}'),
                  )),
                ]
              ],
            ),
          ),
        );
      },
    );
  }
}
