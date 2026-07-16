import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/status_badge.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.customerHome),
        title: const Text('Booking confirmed'),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSizes.pagePadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSizes.xl),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: AppColors.success,
                      child: Icon(Icons.check, color: Colors.white, size: 36),
                    ),
                    const SizedBox(height: AppSizes.lg),
                    const Text('Booking created', style: AppTextStyles.h1),
                    const SizedBox(height: AppSizes.sm),
                    const Text(
                      'Your request was sent to the provider. It starts as pending.',
                      style: AppTextStyles.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSizes.lg),
                    StatusBadge.status(AppStatus.pending),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.xl),
              CustomButton(
                label: 'View My Bookings',
                onPressed: () => context.push(AppRoutes.myBookings),
              ),
              const SizedBox(height: AppSizes.md),
              CustomButton(
                label: 'Back to Home',
                variant: CustomButtonVariant.outline,
                onPressed: () => context.go(AppRoutes.customerHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
