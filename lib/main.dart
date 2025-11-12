import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/network/api_service.dart';
import 'package:task_noviindus/core/routes/routes.dart';
import 'package:task_noviindus/core/services/navigation_service.dart';
import 'package:task_noviindus/data/repositories/auth_repository.dart';
import 'package:task_noviindus/data/repositories/feed_repository.dart';
import 'package:task_noviindus/presentation/add_feed/provider/add_feed_provider.dart';
import 'package:task_noviindus/presentation/home/provider/feed_playing_provider.dart';
import 'package:task_noviindus/presentation/home/provider/home_provider.dart';
import 'package:task_noviindus/presentation/login/provider/auth_provider.dart';
import 'package:task_noviindus/presentation/my_feed/provider/my_feed_provider.dart';
import 'package:task_noviindus/presentation/splash/provider/splash_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize services
    final apiService = ApiService();
    final authRepository = AuthRepository(apiService);
    final feedRepository = FeedRepository(apiService);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SplashProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
        ChangeNotifierProvider(create: (_) => HomeProvider(feedRepository)),
        ChangeNotifierProvider(create: (_) => FeedVideoProvider()),
        ChangeNotifierProvider(create: (_) => AddFeedProvider()),
        ChangeNotifierProvider(create: (_) => MyFeedProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Noviindus',
        theme: ThemeData(primarySwatch: Colors.blue),
        navigatorKey: NavigationService.navigatorKey,
        initialRoute: Routes.splash,
        onGenerateRoute: Routes.onGenerateRoute,
      ),
    );
  }
}
