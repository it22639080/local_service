import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/premium_animated.dart';
import '../../data/models/notification_model.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    this.onTap,
    this.onDelete,
  });

  final NotificationModel notification;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return PremiumEntrance(
      child: AppCard(
        onTap: onTap,
        gradient: notification.isRead ? null : AppColors.softGradient,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: _color.withValues(alpha: 0.18)),
              ),
              child: Icon(_icon, color: _color),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notification.title, style: AppTextStyles.h4),
                  const SizedBox(height: AppSizes.xs),
                  Text(notification.message, style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    DateFormatter.formatDateTime(notification.createdAt),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }

  IconData get _icon {
    if (notification.type.contains('chat')) return Icons.forum_outlined;
    if (notification.type.contains('booking')) {
      return Icons.receipt_long_outlined;
    }
    return Icons.notifications_outlined;
  }

  Color get _color {
    if (notification.type.contains('chat')) return AppColors.secondary;
    if (notification.type.contains('cancel') ||
        notification.type.contains('reject')) {
      return AppColors.danger;
    }
    if (notification.type.contains('complete') ||
        notification.type.contains('accept')) {
      return AppColors.success;
    }
    return AppColors.primary;
  }
}
