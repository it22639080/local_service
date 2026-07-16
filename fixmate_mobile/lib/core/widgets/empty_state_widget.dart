import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';
import 'custom_button.dart';
import 'premium_animated.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.buttonLabel,
    this.onButtonPressed,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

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
                  gradient: AppColors.softGradient,
                  borderRadius: BorderRadius.circular(AppSizes.radiusXxl),
                  boxShadow: AppColors.softShadow,
                ),
                child: Icon(icon, size: 38, color: AppColors.primary),
              ),
              const SizedBox(height: AppSizes.lg),
              Text(title, style: AppTextStyles.h3, textAlign: TextAlign.center),
              if (subtitle != null) ...[
                const SizedBox(height: AppSizes.sm),
                Text(
                  subtitle!,
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
              if (buttonLabel != null && onButtonPressed != null) ...[
                const SizedBox(height: AppSizes.lg),
                CustomButton(
                  label: buttonLabel!,
                  onPressed: onButtonPressed,
                  width: 220,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
