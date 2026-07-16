import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/premium_animated.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      const _OnboardingItem(
        icon: Icons.verified_user_outlined,
        title: 'Verified providers',
        subtitle: 'Browse trusted service pros prepared for approval flows.',
      ),
      const _OnboardingItem(
        icon: Icons.location_on_outlined,
        title: 'Nearby help',
        subtitle: 'Location-ready search for fast local matching.',
      ),
      const _OnboardingItem(
        icon: Icons.calendar_month_outlined,
        title: 'Easy booking',
        subtitle: 'A clean booking journey from request to completion.',
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: AppSizes.pagePadding,
          children: [
            const SizedBox(height: AppSizes.lg),
            const Align(
              alignment: Alignment.centerLeft,
              child: AppBackButton(fallbackRoute: AppRoutes.login),
            ),
            const SizedBox(height: AppSizes.md),
            PremiumEntrance(
              child: AppCard(
                gradient: AppColors.softGradient,
                padding: const EdgeInsets.all(AppSizes.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_outlined,
                        color: Colors.white,
                        size: AppSizes.iconXl,
                      ),
                    ),
                    const SizedBox(height: AppSizes.xl),
                    const Text(
                      'Your home service marketplace',
                      style: AppTextStyles.h1,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    const Text(
                      'FixMate brings clean discovery, booking, and provider management into one mobile-first experience.',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            ...items.asMap().entries.map(
              (entry) => PremiumEntrance(
                delay: Duration(milliseconds: 90 * entry.key),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.md),
                  child: AppCard(
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusLg),
                            boxShadow: AppColors.softShadow,
                          ),
                          child: Icon(entry.value.icon, color: Colors.white),
                        ),
                        const SizedBox(width: AppSizes.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.value.title, style: AppTextStyles.h4),
                              const SizedBox(height: AppSizes.xs),
                              Text(
                                entry.value.subtitle,
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            CustomButton(
              label: 'Get started',
              icon: Icons.arrow_forward,
              onPressed: () async {
                await LocalStorageService.setOnboardingSeen(true);
                if (context.mounted) {
                  context.push(AppRoutes.roleSelection);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}
