import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/main_screen.dart';

class SignInProvider with ChangeNotifier {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final supabase = Supabase.instance.client;

  bool remeberMe = false;
  bool isLoading = false;
  String? error;
  String? emailError;
  String? passwordError;

  SignInProvider() {
    _loadSavedCredentials();
  }

  void toggleRemeberMe(bool? value) {
    remeberMe = value ?? false;
    notifyListeners();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    remeberMe = prefs.getBool('remember_me') ?? false;

    if (remeberMe) {
      emailController.text = prefs.getString('email') ?? '';
      passwordController.text = prefs.getString('password') ?? '';
    }
    notifyListeners();
  }

  Future<bool> shouldAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool('remember_me') ?? false;

    final session = supabase.auth.currentSession;
    final user = supabase.auth.currentUser;

    return remember && session != null && user != null;
  }


  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (remeberMe) {
      await prefs.setBool('remember_me', true);
      await prefs.setString('email', emailController.text);
      await prefs.setString('password', passwordController.text);
    } else {
      await prefs.setBool('remember_me', false);
      await prefs.remove('email');
      await prefs.remove('password');
    }
  }
  Future<void> signInWithGoogle(BuildContext context) async {
    error = null;
    isLoading = true;
    notifyListeners();

    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'soisbelle://login-callback/', // must match your app scheme
      );

      supabase.auth.onAuthStateChange.listen((data) async {
        final AuthChangeEvent event = data.event;
        final Session? session = data.session;

        if (event == AuthChangeEvent.signedIn && session != null) {
          final user = session.user;

          // ⚡ ensure profile exists
          await supabase.from('profiles').upsert({
            'id': user.id,
            'full_name': user.userMetadata?['name'] ?? user.email,
            'avatar_url': user.userMetadata?['avatar_url'],
          });

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        }
      });
    } catch (e) {
      error = "Google Sign-In failed: $e";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error!)),
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn(BuildContext context) async {
    error = null;
    emailError = null;
    passwordError = null;

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty) {
      emailError = "Email cannot be empty";
      notifyListeners();
      return;
    }
    if (password.isEmpty) {
      passwordError = "Password cannot be empty";
      notifyListeners();
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;

      if (user != null) {
        // ⚡ ensure profile exists in DB
        await supabase.from('profiles').upsert({
          'id': user.id,                // same as auth.users.id
          'full_name': user.email,      // or pull from metadata if you store it
          'avatar_url': null,
        });

        // save if remember me checked
        await _saveCredentials();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        error = 'No user found with these credentials';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $error")),
        );
      }
    } catch (e) {
      error = e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $error")),
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
