import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class NotificationBadge extends StatelessWidget {
  const NotificationBadge({
    super.key,
    required this.icon,
    this.count = 0,
    this.onPressed,
  });

  final IconData icon;
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton.filledTonal(onPressed: onPressed, icon: Icon(icon)),
        if (count > 0)
          Positioned(
            right: 5,
            top: 5,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
