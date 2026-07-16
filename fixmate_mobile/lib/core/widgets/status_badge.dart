import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';

enum AppStatus {
  pending,
  accepted,
  rejected,
  inProgress,
  completed,
  cancelled,
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.color,
    this.icon,
  });

  final String label;
  final Color? color;
  final IconData? icon;

  factory StatusBadge.status(AppStatus status) {
    return StatusBadge(
      label: switch (status) {
        AppStatus.pending => 'Pending',
        AppStatus.accepted => 'Accepted',
        AppStatus.rejected => 'Rejected',
        AppStatus.inProgress => 'In progress',
        AppStatus.completed => 'Completed',
        AppStatus.cancelled => 'Cancelled',
      },
      color: switch (status) {
        AppStatus.pending => AppColors.statusPending,
        AppStatus.accepted => AppColors.statusAccepted,
        AppStatus.rejected => AppColors.statusRejected,
        AppStatus.inProgress => AppColors.statusInProgress,
        AppStatus.completed => AppColors.statusCompleted,
        AppStatus.cancelled => AppColors.statusCancelled,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = color ?? _colorFor(label);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            badgeColor.withValues(alpha: 0.15),
            badgeColor.withValues(alpha: 0.07),
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        border: Border.all(color: badgeColor.withValues(alpha: 0.2)),
      ),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 220),
        style: AppTextStyles.bodySmall.copyWith(
          color: badgeColor,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppSizes.iconSm, color: badgeColor),
              const SizedBox(width: AppSizes.xs),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }

  Color _colorFor(String value) {
    final normalized = value.toLowerCase();
    if (normalized.contains('approved') ||
        normalized.contains('completed') ||
        normalized.contains('active')) {
      return AppColors.success;
    }
    if (normalized.contains('pending') || normalized.contains('new')) {
      return AppColors.warning;
    }
    if (normalized.contains('rejected') ||
        normalized.contains('cancelled') ||
        normalized.contains('danger')) {
      return AppColors.danger;
    }
    return AppColors.primary;
  }
}
