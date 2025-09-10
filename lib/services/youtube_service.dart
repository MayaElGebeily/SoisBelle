import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart' as client;

import 'package:googleapis_auth/auth_io.dart';
import 'package:path_provider/path_provider.dart';

import '../models/VideoItem.dart';
import '../models/comments.dart';

class YoutubeService{
  final String apiKey = dotenv.env['YOUTUBE_API_KEY'] ?? '';
  final clientId = ClientId(
    '154372104909-celkla2d4homqobv2cpqpjdsd6s2au04.apps.googleusercontent.com',
    null,
  );
  Future <List<dynamic>> getCaptions(String videoId) async {
    final response = await http.get(Uri.parse('https://www.googleapis.com/youtube/v3/captions?videoId=$videoId&part=snippet&key=$apiKey'));
    return _handleResponse(response);
  }
  Future <List<dynamic>> deleteCaptions(String captionId) async {
    final response = await client.delete(
      Uri.parse('https://www.googleapis.com/youtube/v3/captions?id=$captionId'),
    );    return _handleResponse(response);
  }
  Future<List<VideoItem>> searchVideos(String query) async {

    final response = await http.get(Uri.parse(
      'https://www.googleapis.com/youtube/v3/search?part=snippet&q=$query&type=video&key=$apiKey',
    ));

    final items = _handleResponse(response);
    return items.map<VideoItem>((item) {
      final snippet = item['snippet'];
      final videoId = item['id']['videoId'];
      return VideoItem(
        id: videoId,
        title: snippet['title'],
        description: snippet['description'],
        url: snippet['thumbnails']['high']['url'],
        channelTitle: snippet['channelTitle'],
        publishedAt: DateTime.parse(snippet['publishedAt']),
      );
    }).toList();
  }



  Future<void> insertCaptions({
    required String videoId,
    required String language,
    required String name,
    required String accessToken,
    required String filePath,
  }) async {
    var uri = Uri.parse(
        'https://www.googleapis.com/upload/youtube/v3/captions?part=snippet'
    );
    var request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $accessToken';
    request.fields['snippet'] = json.encode({
      "videoId": videoId,
      "language": language,
      "name": name,
    });
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      filePath,
    ));
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    _handleResponse(response);
  }
  Future<List<Comments>> fetchComments(String videoId , int maxResults) async {
    final url = Uri.parse(
      'https://www.googleapis.com/youtube/v3/commentThreads?part=snippet&videoId=$videoId&key=$apiKey&maxResults=10',
    );

    final response = await http.get(url);
    final List<dynamic> items = _handleResponse(response);

    return items.map((item) => Comments.fromJson(item)).toList();
  }
  Future<Map<String, dynamic>> fetchVideoDetails(String videoId) async {
    final url = Uri.parse(
      'https://www.googleapis.com/youtube/v3/videos?part=snippet,statistics&id=$videoId&key=$apiKey',
    );

    final response = await http.get(url);
    final items = _handleResponse(response);

    if (items.isNotEmpty) {
      final snippet = items[0]['snippet'];
      final stats = items[0]['statistics'];

      return {
        'title': snippet['title'],
        'description': snippet['description'],
        'channelTitle': snippet['channelTitle'],
        'likeCount': stats['likeCount'],
        'viewCount': stats['viewCount'],
        'publishedAt': snippet['publishedAt'],
      };
    } else {
      throw Exception('Video details not found');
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

  Future<void> updateCaptions({
    required String captionId,
    required String videoId,
    required String language,
    required String name,
    required bool isDraft,
    required String accessToken,
  }) async {
    final body = json.encode({
      "id": captionId,
      "snippet": {
        "videoId": videoId,
        "language": language,
        "name": name,
        "isDraft": isDraft,
      }
    });
    final response = await http.put(
      Uri.parse('https://www.googleapis.com/youtube/v3/captions?part=snippet'),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: body,
    );
    _handleResponse(response);
  }

  List<dynamic> _handleResponse(http.Response response) {
    if(response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if(decoded is Map<String, dynamic> && decoded.containsKey('items')){
        return decoded['items'];
      } else {
        return [decoded];
      }
    } else {
      throw Exception('Failed to load videos');
    }
  }
}