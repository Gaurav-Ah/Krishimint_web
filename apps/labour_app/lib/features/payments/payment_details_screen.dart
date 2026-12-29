import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class PaymentDetailsScreen extends StatelessWidget {
  const PaymentDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Payment Details",
          style: AppTextStyles.heading3,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.lg,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [

                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Color(0xffE8F5E9),
                    child: Icon(
                      Icons.check_circle,
                      size: 40,
                      color: AppColors.success,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Payment Successful",
                    style: AppTextStyles.heading3,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "₹550",
                    style: AppTextStyles.heading1.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            _detailTile(
              "Job",
              "Wheat Harvesting",
            ),

            _detailTile(
              "Farmer",
              "Suresh Patil",
            ),

            _detailTile(
              "Date",
              "30 July 2026",
            ),

            _detailTile(
              "Payment Method",
              "Bank Transfer",
            ),

            _detailTile(
              "Transaction ID",
              "#TXN987654321",
            ),

            _detailTile(
              "Status",
              "Completed",
              valueColor: AppColors.success,
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailTile(
    String title,
    String value, {
    Color? valueColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.md,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.bodyLarge.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}