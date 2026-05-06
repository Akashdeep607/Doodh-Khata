import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../controllers/month_detail_controller.dart';
import '../../helpers/date_helper.dart';
import '../../widgets/milk_entry_tile.dart';
import '../../widgets/summary_card.dart';

class MonthDetailView extends GetView<MonthDetailController> {
  const MonthDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          DateHelper.formatMonthYear(
              controller.month.year, controller.month.month),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          // IconButton(
          //   icon: const Icon(Icons.picture_as_pdf),
          //   onPressed: controller.exportPdf,
          //   tooltip: AppStrings.exportPdf,
          // ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }

        return Column(
          children: [
            SummaryCard(
                totalLiters: controller.totalLiters,
                totalAmount: controller.totalAmount),
            Expanded(
              child: controller.entries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox,
                              size: 64,
                              color:
                                  AppColors.primary.withValues(alpha: 0.4)),
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.noRecords.tr,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: controller.entries.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1, indent: 16, endIndent: 16),
                      itemBuilder: (_, i) {
                        final entry = controller.entries[i];
                        return MilkEntryTile(
                          entry: entry,
                          onEdit: () =>
                              controller.navigateToEditRecord(entry),
                          onDelete: () => controller.deleteEntry(entry),
                        );
                      },
                    ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.navigateToAddRecord,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
