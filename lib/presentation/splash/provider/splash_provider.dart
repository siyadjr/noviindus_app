import 'package:flutter/material.dart';
import 'package:task_noviindus/presentation/login/screen/login_screen.dart';

class SplashProvider extends ChangeNotifier {
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  SplashProvider() {
    _startSplashTimer();
  }

  void _startSplashTimer() async {
    await Future.delayed(const Duration(seconds: 3));
    _isLoading = false;
    notifyListeners();
  }
  void navigateToLogin(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  } 
}
