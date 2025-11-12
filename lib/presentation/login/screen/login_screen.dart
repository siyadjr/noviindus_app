import 'package:flutter/material.dart';
import 'package:flutter_animator/flutter_animator.dart';
import 'package:flutter_animator/widgets/fading_entrances/fade_in_left.dart';
import 'package:flutter_animator/widgets/fading_entrances/fade_in_right.dart';
import 'package:provider/provider.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';
import 'package:task_noviindus/core/utils/theme/app_text_styles.dart';
import 'package:task_noviindus/core/utils/theme/custom_text_form_field.dart';
import 'package:task_noviindus/presentation/login/provider/auth_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) => Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: size.height * 0.02),
                FadeInLeft(
                  child: const Text(
                    'Enter Your\nMobile Number',
                    style: AppTextStyles.title,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 360,
                  child: FadeInLeft(
                    child: Text(
                      'Lorem ipsum dolor sit amet consectetur. Porta at id hac vitae. Et tortor at vehicula euismod mi viverra.',
                      style: AppTextStyles.body,
                    ),
                  ),
                ),
                SizedBox(height: size.height * 0.04),

                FadeInRight(
                  preferences: AnimationPreferences(
                    duration: const Duration(milliseconds: 1200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF3B3B3B)),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {},
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              child: Row(
                                children: const [
                                  Text('+91', style: AppTextStyles.countryCode),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Color(0xFF9A9A9A),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: CustomTextFormField(
                          hintText: 'Enter Mobile Number..',
                          keyboardType: TextInputType.phone,
                          controller: authProvider.phoneController,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                Align(
                  alignment: Alignment.center,
                  child: FadeInUp(
                    preferences: AnimationPreferences(
                      duration: const Duration(milliseconds: 1200),
                    ),
                    child: SizedBox(
                      width: 150,
                      height: 48,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: const Color(0xFF3B3B3B),
                                ),
                                color: Colors.transparent,
                              ),
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(
                                left: 18,
                                right: 64,
                              ),
                              child: const Text(
                                'Continue',
                                style: AppTextStyles.continewButton,
                              ),
                            ),
                          ),

                          Positioned(
                            right: 4,
                            top: 4,
                            bottom: 4,
                            child: GestureDetector(
                              onTap: () {
                                authProvider.postData();
                              },
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.4),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: authProvider.state == AuthState.loading
                                    ? const Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppColors.white,
                                              ),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.arrow_forward,
                                        color: AppColors.white,
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.06),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
