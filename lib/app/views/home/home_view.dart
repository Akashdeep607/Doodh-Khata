import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../controllers/home_controller.dart';
import '../../localization/translation_keys.dart';
import '../../widgets/month_card.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(AppStrings.appName.tr,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: controller.navigateToSettings,
            tooltip: AppStrings.settings.tr,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }

        final years = controller.availableYears;
        final filtered = controller.filteredMonths;

        return Column(
          children: [
            // Year filter strip
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: years.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final year = years[i];
                  final selected = controller.selectedYear.value == year;
                  return ChoiceChip(
                    label: Text(
                      year.toString(),
                      style: TextStyle(
                        color: selected ? AppColors.primary : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.white,
                    backgroundColor: AppColors.primary,
                    side: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.4)),
                    onSelected: (_) => controller.selectYear(year),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            // Month list
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.water_drop_outlined,
                              size: 72,
                              color:
                                  AppColors.primary.withValues(alpha: 0.4)),
                          const SizedBox(height: 16),
                          Text(
                            TrKeys.noRecordsForYear.trParams({
                              'year': controller.selectedYear.value.toString()
                            }),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final month = filtered[i];
                        return MonthCard(
                            month: month,
                            onTap: () =>
                                controller.navigateToMonthDetail(month));
                      },
                    ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.navigateToAddRecord,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(AppStrings.addRecord.tr),
      ),
    );
  }
}
