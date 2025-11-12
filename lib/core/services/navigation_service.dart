import 'package:flutter/material.dart';
import 'package:task_noviindus/core/routes/routes.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  static Future<dynamic> navigateToReplacement(
    String routeName, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!.pushReplacementNamed(
      routeName,
      arguments: arguments,
    );
  }

  static Future<dynamic> navigateToRemoveUntil(
    String routeName, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static void pop({Object? result}) {
    return navigatorKey.currentState!.pop(result);
  }

  static void popAll() {
    return navigatorKey.currentState!.popUntil((route) => route.isFirst);
  }

  // Preset functions for common navigation
  static Future<dynamic> goToSplash() {
    return navigateToRemoveUntil(Routes.splash);
  }

  static Future<dynamic> goToLogin() {
    return navigateTo(Routes.login);
  }

  static Future<dynamic> goToLoginAndRemoveAll() {
    return navigateToRemoveUntil(Routes.login);
  }

  static Future<dynamic> goToHome() {
    return navigateTo(Routes.home);
  }

  static Future<dynamic> goToHomeAndRemoveAll() {
    return navigateToRemoveUntil(Routes.home);
  }
}
