import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';
import 'premium_animated.dart';

enum CustomButtonVariant { primary, secondary, outline, ghost }

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = CustomButtonVariant.primary,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final CustomButtonVariant variant;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final child = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: isLoading
          ? const SizedBox(
              key: ValueKey('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppSizes.iconMd),
                  const SizedBox(width: AppSizes.sm),
                ],
                Text(label),
              ],
            ),
    );

    final enabled = onPressed != null && !isLoading;

    return PressScale(
      enabled: enabled,
      child: SizedBox(
        width: width ?? double.infinity,
        height: AppSizes.buttonHeight,
        child: switch (variant) {
          CustomButtonVariant.outline => OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              child: child,
            ),
          CustomButtonVariant.ghost => TextButton(
              onPressed: isLoading ? null : onPressed,
              child: child,
            ),
          _ => DecoratedBox(
              decoration: BoxDecoration(
                gradient: enabled
                    ? (variant == CustomButtonVariant.secondary
                        ? const LinearGradient(
                            colors: [
                              AppColors.secondary,
                              AppColors.primaryLight,
                            ],
                          )
                        : AppColors.brandGradient)
                    : null,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                boxShadow: enabled ? AppColors.softShadow : null,
              ),
              child: ElevatedButton(
                onPressed: isLoading ? null : onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: AppColors.textLight,
                  shadowColor: Colors.transparent,
                  textStyle: AppTextStyles.button,
                ),
                child: child,
              ),
            ),
        },
      ),
    );
  }
}
