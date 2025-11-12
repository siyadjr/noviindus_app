import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';
import 'package:task_noviindus/presentation/splash/provider/splash_provider.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SplashProvider>(
      builder: (context, splashProvider, _) {
        if (!splashProvider.isLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            splashProvider.navigateToLogin(context);
          });
        }

        return Scaffold(
          backgroundColor: AppColors.primary,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.rocket_launch_outlined,
                  size: 100,
                  color: AppColors.white,
                ),
                const SizedBox(height: 20),
                const Text(
                  'NoviIndus App',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                const CircularProgressIndicator(color: AppColors.white),
              ],
            ),
          ),
        );
      },
    );
  }
}
