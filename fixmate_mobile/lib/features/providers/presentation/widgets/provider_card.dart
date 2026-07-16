import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/premium_animated.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/provider_model.dart';
import 'provider_rating_row.dart';

class ProviderCard extends StatelessWidget {
  const ProviderCard({
    super.key,
    required this.provider,
    this.onTap,
    this.onBookNow,
  });

  final ProviderModel provider;
  final VoidCallback? onTap;
  final VoidCallback? onBookNow;

  @override
  Widget build(BuildContext context) {
    return PremiumEntrance(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    gradient: provider.isFeatured
                        ? AppColors.brandGradient
                        : AppColors.softGradient,
                    borderRadius: BorderRadius.circular(AppSizes.radiusXl),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Icon(
                    provider.isFeatured
                        ? Icons.workspace_premium_outlined
                        : Icons.home_repair_service_outlined,
                    color: provider.isFeatured ? Colors.white : AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              provider.businessName,
                              style: AppTextStyles.h3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (provider.isFeatured)
                            const StatusBadge(
                              label: 'Featured',
                              icon: Icons.bolt_outlined,
                              color: AppColors.accent,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        provider.categoryNames,
                        style: AppTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSizes.sm),
                      ProviderRatingRow(
                        rating: provider.ratingAverage,
                        totalReviews: provider.totalReviews,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if ((provider.bio ?? '').isNotEmpty) ...[
              const SizedBox(height: AppSizes.md),
              Text(
                provider.bio!,
                style: AppTextStyles.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: AppSizes.md),
            Wrap(
              spacing: AppSizes.sm,
              runSpacing: AppSizes.sm,
              children: [
                _InfoPill(
                  icon: Icons.location_on_outlined,
                  label: provider.distanceKm == null
                      ? 'Nearby'
                      : '${provider.distanceKm!.toStringAsFixed(1)} km',
                ),
                _InfoPill(
                  icon: Icons.payments_outlined,
                  label: provider.priceRangeText,
                ),
                _InfoPill(
                  icon: Icons.task_alt_outlined,
                  label: '${provider.completedJobs} jobs',
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            CustomButton(
              label: 'Book Now',
              icon: Icons.calendar_month_outlined,
              onPressed: onBookNow,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.softBackground.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: AppSizes.xs),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
