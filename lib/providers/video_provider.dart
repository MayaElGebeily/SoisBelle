import 'package:flutter/foundation.dart';
import '../models/VideoItem.dart';
import '../services/youtube_service.dart';

class VideoProvider extends ChangeNotifier {
  List<VideoItem> _videos = [];
  bool _isLoading = false;
  String? _error;

  List<VideoItem> get videos => _videos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> searchVideos(String query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final youtubeService = YoutubeService(); // ✅ create an instance
      _videos = await youtubeService.searchVideos(query);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }



  Future<void> fetchFeminineVideos({bool isPremium = false}) async {
    // Default queries for everyone (free users)
    final queries = [

      'yoga for women',
      'makeup',
      'fashion for women',
      'smaller waist for women',
      'makeup tutorial',
      'natural makeup look',
      'evening makeup look',
      'outfit ideas for girls',
      'fashion tips for women',
      'soft girl aesthetic',
      'summer fashion haul',
      'nail art designs 2025',
      'get ready with me',
      'pink makeup tutorial',
      'minimalist makeup look',
      'how to style curtain bangs',
      'date night outfit ideas',
      'smokey eye tutorial for beginners',
      'Y2K fashion aesthetic',
      'drugstore makeup favorites 2025',
      'how to do a french manicure at home',
      'graphic eyeliner looks',
      'capsule wardrobe essentials',
      'fall outfit inspiration',
      'clean girl makeup tutorial',
      'what to wear to a concert',
      'cute hairstyles for medium hair',
      'how to take aesthetic photos of yourself',
      'thrift flip clothing ideas',
      '5 ways to style a white t-shirt',
    ];

    // 🔓 Premium-only queries (extra content)
    final premiumQueries = [
      'how to get rid of dark circles',
      'at-home pilates workout for beginners',
      'journal prompts for self love',
      'healthy meal prep for the week',
      'how to use a gua sha for face slimming',
      'vitamin C serums for bright skin',
      'how to fix damaged hair barrier',
      'remedies for hormonal acne',
      'digital planner setup aesthetic',
      'how to look more feminine and elegant',
      'the ultimate guide to retinol',
      'confidence building exercises',
      'vision board ideas for 2026',
      'how to romanticize your life',
      'at-home spa day routine',
      'natural remedies for hair fall',
      'how to fix your sleep schedule',
      'skincare ingredients you should never mix',
      'mindful morning meditation',
      'how to find your personal style',
      'budgeting tips for young women',
      'supplements for glowing skin and healthy hair',
      'skin care routine for glowing skin',
      'hair care tips for long hair',
      'curly hair routine',
      'feminine hygiene tips',
      'self care routine',
      'morning routine aesthetic',
      'night skincare routine',
      'diy face masks',
      'body care routine',
      'how to boost confidence for girls',
      'glow up transformation',
      'heatless curls tutorial',
      'korean skincare routine',
      'face massage for jawline',
      'how to look pretty naturally',
      'school morning routine for girls',
      'eyebrow tutorial for beginners',
      'shower routine for soft skin',
      'hair growth secrets for girls',
      'acne skincare routine 2025',
      'budget-friendly skincare products',
      'facial yoga exercises',
    ];

    _isLoading = true;
    _error = null;
    _videos = [];
    notifyListeners();

    try {
      // Combine free + premium if applicable
      final activeQueries = [...queries, if (isPremium) ...premiumQueries];

      for (String query in activeQueries) {
        final videos = await YoutubeService().searchVideos(query);
        _videos.addAll(videos);
      }

      // remove duplicates by id
      final uniqueIds = <String>{};
      _videos = _videos.where((video) => uniqueIds.add(video.id)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
