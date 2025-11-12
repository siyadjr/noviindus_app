import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/presentation/splash/provider/splash_provider.dart';
import 'package:task_noviindus/presentation/splash/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => SplashProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Noviindus',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const SplashScreen(),
      ),
    );
  }
}
