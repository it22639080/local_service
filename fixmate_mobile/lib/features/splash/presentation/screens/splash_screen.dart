import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/storage/secure_storage_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final token = await SecureStorageService.getAccessToken();
    final role = await SecureStorageService.getUserRole();
    if (!mounted) return;

    if (token != null && role == 'PROVIDER') {
      context.go(AppRoutes.providerApplicationStatus);
      return;
    }
    if (token != null) {
      context.go(AppRoutes.customerHome);
      return;
    }
    context.go(
      LocalStorageService.hasSeenOnboarding
          ? AppRoutes.login
          : AppRoutes.onboarding,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: SafeArea(
          child: Padding(
            padding: AppSizes.pagePadding,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppSizes.radiusXxl),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.24),
                        blurRadius: 34,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.home_repair_service_outlined,
                    color: Colors.white,
                    size: 46,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 420.ms, curve: Curves.easeOutCubic)
                    .scale(
                      begin: const Offset(0.88, 0.88),
                      end: const Offset(1, 1),
                      duration: 520.ms,
                      curve: Curves.easeOutBack,
                    ),
                const SizedBox(height: AppSizes.lg),
                Text(
                  'FixMate',
                  style: AppTextStyles.h1.copyWith(
                    color: Colors.white,
                    fontSize: 34,
                  ),
                )
                    .animate(delay: 180.ms)
                    .fadeIn(duration: 360.ms)
                    .slideY(begin: 0.12, end: 0),
                const SizedBox(height: AppSizes.sm),
                Text(
                  'Trusted local services, beautifully simple.',
                  style: AppTextStyles.body.copyWith(color: Colors.white70),
                  textAlign: TextAlign.center,
                )
                    .animate(delay: 280.ms)
                    .fadeIn(duration: 360.ms)
                    .slideY(begin: 0.1, end: 0),
                const SizedBox(height: AppSizes.xl),
                const SizedBox(
                  width: 140,
                  child: LinearProgressIndicator(
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                    borderRadius: BorderRadius.all(Radius.circular(99)),
                  ),
                ).animate(delay: 380.ms).fadeIn(duration: 320.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
