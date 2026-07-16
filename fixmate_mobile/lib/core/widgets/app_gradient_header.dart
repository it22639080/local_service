import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';
import 'premium_animated.dart';

class AppGradientHeader extends StatelessWidget {
  const AppGradientHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return PremiumEntrance(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(AppSizes.radiusXxl),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.22),
              blurRadius: 34,
              offset: const Offset(0, 18),
            ),
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.16),
              blurRadius: 50,
              offset: const Offset(0, 28),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              top: -34,
              child: _HighlightBand(width: 150, height: 52),
            ),
            Positioned(
              right: 26,
              bottom: -24,
              child: _HighlightBand(width: 110, height: 38, opacity: 0.1),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[
                  Align(alignment: Alignment.topLeft, child: leading!),
                  const SizedBox(width: AppSizes.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (icon != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSizes.md),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusLg),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Icon(icon, color: Colors.white),
                        ),
                        const SizedBox(height: AppSizes.lg),
                      ],
                      Text(
                        title,
                        style: AppTextStyles.h1.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        subtitle,
                        style:
                            AppTextStyles.body.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSizes.md),
                  trailing!,
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightBand extends StatelessWidget {
  const _HighlightBand({
    required this.width,
    required this.height,
    this.opacity = 0.14,
  });

  final double width;
  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: -0.55,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
        ),
      ),
    );
  }
}
