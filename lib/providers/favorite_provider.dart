import 'package:flutter/cupertino.dart';

class FavoriteProvider with ChangeNotifier{
  final Set<String> _favoriteVideoIds = {};
  Set<String> get favoriteVideoIds => _favoriteVideoIds;
  void toggleFavorite(String videoId) {
    if (_favoriteVideoIds.contains(videoId)) {
      _favoriteVideoIds.remove(videoId);
    } else {
      _favoriteVideoIds.add(videoId);
    }
    notifyListeners();
  }
  bool isFavorite(String videoId) {
    return _favoriteVideoIds.contains(videoId);
  }

}