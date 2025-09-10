import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/signIn.dart';

class SignUpProvider with ChangeNotifier {
  final emailController = TextEditingController();
  final fullNameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final supabase = Supabase.instance.client;

  bool agreeToPrivacy = false;
  bool isLoading = false;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;
  String? error;
  String? fullNameError;

  void togglePrivacy(bool? value) {
    agreeToPrivacy = value ?? false;
    notifyListeners();
  }

  Future<void> signUp(BuildContext context) async {
    if (!validateForm()) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (response.user != null) {
        await supabase.from('users').insert({
          'id': response.user!.id,
          'email': response.user!.email,
          'full_name': fullNameController.text.trim(),
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Check your email to confirm sign-up")),
        );
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => SignInScreen(),),
        );
      }
    } on AuthException catch (e) {
      error = e.message;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }

  }
  Future<void> signUpWithGoogle(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'soisbelle://login-callback/',
      );

      // Supabase will either sign up a new user or sign in an existing one.
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google Sign-Up failed: $e")),
      );
    }
  }

  bool validateForm() {
    emailError = null;
    passwordError = null;
    confirmPasswordError = null;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    bool isValid = true;

    if (email.isEmpty || !_isValidEmail(email)) {
      emailError = 'Please enter a valid email address';
      isValid = false;
    }
    if (fullNameController.text.trim().isEmpty) {
      fullNameError = 'Please enter your full name';
      isValid = false;
    }

    if (password.length < 6) {
      passwordError = 'Password must be at least 6 characters';
      isValid = false;
    }

    if (password != confirmPassword) {
      confirmPasswordError = 'Passwords do not match';
      isValid = false;
    }

    notifyListeners();
    return isValid;
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fullNameController.dispose();
    super.dispose();
  }
}
