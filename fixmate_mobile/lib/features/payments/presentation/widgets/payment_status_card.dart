import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/payment_model.dart';

class PaymentStatusCard extends StatelessWidget {
  const PaymentStatusCard({super.key, required this.payment});

  final PaymentModel payment;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.softGradient,
      padding: const EdgeInsets.all(AppSizes.xl),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.success,
            child: Icon(Icons.check_rounded, color: Colors.white, size: 34),
          ),
          const SizedBox(height: AppSizes.lg),
          const Text('Payment recorded', style: AppTextStyles.h2),
          const SizedBox(height: AppSizes.sm),
          StatusBadge(label: payment.paymentStatus),
          const SizedBox(height: AppSizes.lg),
          Text('LKR ${payment.amount.round()}', style: AppTextStyles.h1),
          const SizedBox(height: AppSizes.xs),
          Text(
            payment.transactionId ?? payment.id,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
