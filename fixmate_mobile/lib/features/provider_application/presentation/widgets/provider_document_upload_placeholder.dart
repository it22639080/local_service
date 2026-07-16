import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

class ProviderDocumentUploadPlaceholder extends StatelessWidget {
  const ProviderDocumentUploadPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      gradient: AppColors.softGradient,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.card,
            child: Icon(Icons.upload_file_outlined, color: AppColors.primary),
          ),
          SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Verification documents', style: AppTextStyles.h4),
                SizedBox(height: AppSizes.xs),
                Text(
                  'Document uploads will be connected in a later verification phase.',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
