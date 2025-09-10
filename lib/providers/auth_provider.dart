import 'package:flutter/cupertino.dart';

class AuthProvider with ChangeNotifier{
  String email = '';
  String password = '';
  String ConfirmPassword = '';
  bool remeberMe = false;
  bool agreedToPrivacy = false;

  void setEmail(String Email){
    email = Email;
    notifyListeners();
  }
  void setPassword(String Pass){
    password = Pass;
    notifyListeners();
  }
  void setConfirmPassword(String ConfirmPass){
    ConfirmPassword = ConfirmPass;
    notifyListeners();
  }
  void toggleRemeberMe(bool value){
    remeberMe = value;
    notifyListeners();
  }
  void togglePrivacy(bool value){
    agreedToPrivacy = value;
    notifyListeners();
  }
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;
  void login(){
    _isLoggedIn = true;
    notifyListeners();
  }
  void logout(){
    _isLoggedIn = false;
    notifyListeners();
  }

}