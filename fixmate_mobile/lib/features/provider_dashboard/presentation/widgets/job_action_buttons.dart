import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/widgets/custom_button.dart';

class JobActionButtons extends StatelessWidget {
  const JobActionButtons({
    super.key,
    required this.status,
    this.isLoading = false,
    this.onAccept,
    this.onReject,
    this.onStart,
    this.onComplete,
  });

  final String status;
  final bool isLoading;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    if (status == 'pending') {
      return Row(
        children: [
          Expanded(
            child: CustomButton(
              label: 'Reject',
              variant: CustomButtonVariant.outline,
              isLoading: isLoading,
              onPressed: isLoading ? null : onReject,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: CustomButton(
              label: 'Accept',
              isLoading: isLoading,
              onPressed: isLoading ? null : onAccept,
            ),
          ),
        ],
      );
    }
    if (status == 'accepted') {
      return CustomButton(
        label: 'Start job',
        icon: Icons.play_arrow_outlined,
        isLoading: isLoading,
        onPressed: isLoading ? null : onStart,
      );
    }
    if (status == 'in_progress') {
      return CustomButton(
        label: 'Complete job',
        icon: Icons.check_circle_outline,
        isLoading: isLoading,
        onPressed: isLoading ? null : onComplete,
      );
    }
    return const SizedBox.shrink();
  }
}
