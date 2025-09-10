import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class IncognitoProvider extends ChangeNotifier {
  bool isIncognito = false;

  Future<void> loadIncognitoStatus() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId != null) {
      final response = await Supabase.instance.client
          .from('profiles')
          .select('private')
          .eq('id', userId)
          .maybeSingle();

      if (response != null && response['private'] != null) {
        isIncognito = response['private'] as bool;
        notifyListeners();
      }
    }
  }

  Future<void> toggleIncognito() async {
    isIncognito = !isIncognito;

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId != null) {
      await Supabase.instance.client
          .from('profiles')
          .update({'private': isIncognito})
          .eq('id', userId);
    }

    notifyListeners();
  }
}
