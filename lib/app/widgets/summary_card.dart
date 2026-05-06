import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../helpers/date_helper.dart';

class SummaryCard extends StatelessWidget {
  final double totalLiters;
  final double totalAmount;

  const SummaryCard({
    super.key,
    required this.totalLiters,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      color: AppColors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        child: Row(
          children: [
            Expanded(
              child: _StatItem(
                label: AppStrings.totalLiters.tr,
                value: DateHelper.formatLiters(totalLiters),
                icon: Icons.water_drop,
              ),
            ),
            Container(width: 1, height: 48, color: Colors.white30),
            Expanded(
              child: _StatItem(
                label: AppStrings.totalAmount.tr,
                value: DateHelper.formatCurrency(totalAmount),
                icon: Icons.currency_rupee,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}
