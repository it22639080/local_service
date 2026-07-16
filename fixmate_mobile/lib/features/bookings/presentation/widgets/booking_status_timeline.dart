import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';

class BookingStatusTimeline extends StatelessWidget {
  const BookingStatusTimeline({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    const steps = ['pending', 'accepted', 'in_progress', 'completed'];
    final currentIndex = steps.indexOf(status);

    return Column(
      children: [
        for (var index = 0; index < steps.length; index++)
          _TimelineStep(
            label: _label(steps[index]),
            isActive: currentIndex >= index,
            isLast: index == steps.length - 1,
          ),
      ],
    );
  }

  String _label(String value) {
    return switch (value) {
      'pending' => 'Pending request',
      'accepted' => 'Provider accepted',
      'in_progress' => 'Job in progress',
      'completed' => 'Completed',
      _ => value,
    };
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.isActive,
    required this.isLast,
  });

  final String label;
  final bool isActive;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.border;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(radius: 8, backgroundColor: color),
            if (!isLast)
              Container(width: 2, height: 34, color: AppColors.border),
          ],
        ),
        const SizedBox(width: AppSizes.md),
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(
              color: isActive ? AppColors.textDark : AppColors.textMuted,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
