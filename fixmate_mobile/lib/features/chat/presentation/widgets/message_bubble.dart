import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/premium_animated.dart';
import '../../data/models/message_model.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
  });

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final textColor = isMine ? Colors.white : AppColors.textDark;

    return PremiumEntrance(
      offset: isMine ? 10 : 16,
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 290),
          margin: const EdgeInsets.only(bottom: AppSizes.sm),
          padding: const EdgeInsets.all(AppSizes.md),
          decoration: BoxDecoration(
            gradient: isMine ? AppColors.brandGradient : AppColors.glassGradient,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppSizes.radiusLg),
              topRight: const Radius.circular(AppSizes.radiusLg),
              bottomLeft: Radius.circular(
                isMine ? AppSizes.radiusLg : AppSizes.radiusSm,
              ),
              bottomRight: Radius.circular(
                isMine ? AppSizes.radiusSm : AppSizes.radiusLg,
              ),
            ),
            border: isMine ? null : Border.all(color: AppColors.borderLight),
            boxShadow: isMine ? AppColors.softShadow : AppColors.premiumShadow,
          ),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isMine) ...[
                Text(
                  message.senderName,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
              ],
              Text(
                message.messageText ?? 'Attachment',
                style: AppTextStyles.body.copyWith(color: textColor),
              ),
              const SizedBox(height: AppSizes.xs),
              Text(
                '${DateFormatter.formatTime(message.createdAt)}${isMine ? ' - sent' : ''}',
                style: AppTextStyles.bodySmall.copyWith(
                  color: isMine ? Colors.white70 : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
