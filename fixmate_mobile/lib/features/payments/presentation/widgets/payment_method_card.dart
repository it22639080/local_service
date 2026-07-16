import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

class PaymentMethodCard extends StatelessWidget {
  const PaymentMethodCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.lg),
      gradient: isSelected ? AppColors.softGradient : null,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: isSelected ? AppColors.brandGradient : AppColors.softGradient,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              boxShadow: isSelected ? AppColors.softShadow : null,
            ),
            child: Icon(icon, color: isSelected ? Colors.white : AppColors.primary),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: AppTextStyles.h4)),
                    if (badge != null)
                      Text(
                        badge!,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.xs),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: isSelected ? AppColors.primary : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}
