import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_gradient_header.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: AppSizes.pagePadding,
          children: [
            const SizedBox(height: AppSizes.xl),
            const AppGradientHeader(
              leading: AppBackButton(
                fallbackRoute: AppRoutes.login,
                color: Colors.white,
              ),
              title: 'How will you use FixMate?',
              subtitle:
                  'Choose a starting path. You can still expand this later as the app grows.',
              icon: Icons.switch_account_outlined,
            ),
            const SizedBox(height: AppSizes.xl),
            _RoleCard(
              icon: Icons.search_outlined,
              title: 'I need a service',
              subtitle:
                  'Find nearby providers, compare options, and book help.',
              onTap: () => _selectRole(context, 'CUSTOMER'),
            ),
            const SizedBox(height: AppSizes.md),
            _RoleCard(
              icon: Icons.work_outline,
              title: 'I provide services',
              subtitle: 'Prepare your provider profile and manage future jobs.',
              onTap: () => _selectRole(context, 'PROVIDER'),
            ),
            const SizedBox(height: AppSizes.lg),
            TextButton(
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.login),
              child: const Text('I already have an account'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectRole(BuildContext context, String role) async {
    await LocalStorageService.setSelectedRole(role);
    if (context.mounted) {
      context.push(AppRoutes.register);
    }
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h3),
                const SizedBox(height: AppSizes.xs),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
