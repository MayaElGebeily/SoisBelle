import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeProvider with ChangeNotifier {
  String? _avatarUrl;
  bool _incognito = false;

  String? get avatarUrl => _avatarUrl;
  bool get incognito => _incognito;

  final supabase = Supabase.instance.client;

  /// Load avatar when user logs in
  Future<void> loadAvatar() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final response = await supabase
        .from('users')
        .select('avatar_url')
        .eq('id', user.id)
        .maybeSingle();

    _avatarUrl = response?['avatar_url'];
    notifyListeners();
  }
  Future<void> updateAvatar(String newUrl) async {
    _avatarUrl = newUrl;
    notifyListeners();
  }

  /// Toggle incognito
  void toggleIncognito() {
    _incognito = !_incognito;
    notifyListeners();
  }
}
