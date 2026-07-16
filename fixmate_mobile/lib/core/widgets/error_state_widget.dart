import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';
import 'custom_button.dart';
import 'premium_animated.dart';

class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    super.key,
    required this.error,
    this.onRetry,
  });

  final String error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: PremiumEntrance(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusXxl),
                  boxShadow: AppColors.softShadow,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 38,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              const Text('Something went wrong', style: AppTextStyles.h3),
              const SizedBox(height: AppSizes.sm),
              Text(
                error,
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSizes.lg),
                CustomButton(
                  label: 'Try again',
                  icon: Icons.refresh,
                  onPressed: onRetry,
                  width: 180,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
