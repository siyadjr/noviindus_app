import 'package:flutter/material.dart';
import 'package:task_noviindus/presentation/splash/screens/splash_screen.dart';
import 'package:task_noviindus/presentation/login/screen/login_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/home';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
    };
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Unknown Route')),
        body: Center(child: Text('No route defined for ${settings.name}')),
      ),
    );
  }
}
