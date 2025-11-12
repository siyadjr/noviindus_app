import 'package:flutter/material.dart';
import 'package:task_noviindus/presentation/add_feed/screen/add_feed_screen.dart';
import 'package:task_noviindus/presentation/home/screen/home_screen.dart';
import 'package:task_noviindus/presentation/my_feed/screen/my_feed_screen.dart';
import 'package:task_noviindus/presentation/splash/screens/splash_screen.dart';
import 'package:task_noviindus/presentation/login/screen/login_screen.dart';

class Routes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/home';
  static const String addFeed = '/addFeed';
  static const String profile = '/profile';
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case addFeed:
        // Placeholder for Add Feed Screen
        return MaterialPageRoute(builder: (_) => AddFeedScreen());
      case profile:
        // Placeholder for Profile Screen
        return MaterialPageRoute(builder: (_) => MyFeedScreen());
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}

class ProfileScreen {}
