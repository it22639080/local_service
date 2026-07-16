import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/provider_application_provider.dart';

class ProviderApplicationStatusScreen extends ConsumerWidget {
  const ProviderApplicationStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(providerProfileProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('Application status'),
      ),
      body: SafeArea(
        child: profileState.when(
          loading: () => const LoadingWidget(message: 'Checking profile...'),
          error: (error, stackTrace) => ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Start provider setup',
                subtitle: 'Create your service profile to receive bookings.',
                icon: Icons.assignment_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              ErrorStateWidget(
                error:
                    'No provider profile found yet. Submit your application to continue.',
                onRetry: () => context.push(AppRoutes.providerApplication),
              ),
            ],
          ),
          data: (profile) {
            final status = profile.approvalStatus.toLowerCase();
            final title = switch (status) {
              'approved' => 'You are approved',
              'rejected' => 'Application needs updates',
              'suspended' => 'Account suspended',
              _ => 'Your profile is under review',
            };
            final subtitle = switch (status) {
              'approved' => 'You can now manage requests and jobs.',
              'rejected' => 'Update your profile and resubmit when ready.',
              'suspended' => 'Please contact FixMate support for help.',
              _ => 'The admin team will review your business details soon.',
            };

            return ListView(
              padding: AppSizes.pagePadding,
              children: [
                AppGradientHeader(
                  title: title,
                  subtitle: subtitle,
                  icon: Icons.verified_user_outlined,
                ),
                const SizedBox(height: AppSizes.xl),
                Container(
                  padding: const EdgeInsets.all(AppSizes.lg),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppSizes.radiusXl),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(label: profile.approvalStatus),
                      const SizedBox(height: AppSizes.md),
                      Text(profile.businessName, style: AppTextStyles.h2),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        profile.bio ?? 'No bio provided.',
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: AppSizes.md),
                      Text(
                        profile.address ?? 'Address unavailable',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
                if (status == 'approved')
                  CustomButton(
                    label: 'Go to Provider Dashboard',
                    onPressed: () => context.go(AppRoutes.providerDashboard),
                  )
                else if (status == 'rejected')
                  CustomButton(
                    label: 'Edit and resubmit profile',
                    onPressed: () =>
                        context.push(AppRoutes.providerServiceProfile),
                  )
                else if (status == 'suspended')
                  const Text(
                    'Support contact placeholder: support@fixmate.local',
                    style: AppTextStyles.bodySmall,
                  )
                else
                  CustomButton(
                    label: 'Refresh status',
                    variant: CustomButtonVariant.outline,
                    onPressed: () => ref.invalidate(providerProfileProvider),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
