import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../router/app_router.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    this.fallbackRoute = AppRoutes.login,
    this.color,
  });

  final String fallbackRoute;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      onPressed: () {
        if (context.canPop()) {
          context.pop();
          return;
        }
        context.go(fallbackRoute);
      },
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: color ?? AppColors.textDark,
      ),
    );
  }
}
