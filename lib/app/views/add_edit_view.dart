import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../controllers/add_edit_controller.dart';
import '../helpers/date_helper.dart';
import '../widgets/liter_selector.dart';

class AddEditView extends GetView<AddEditController> {
  const AddEditView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Obx(
          () => Text(
            controller.isEditing.value ? AppStrings.editRecord.tr : AppStrings.addRecord.tr,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel(AppStrings.date.tr),
            const SizedBox(height: 8),
            _DateSelector(controller: controller),
            const SizedBox(height: 24),
            _SectionLabel(AppStrings.liters.tr),
            const SizedBox(height: 8),
            Obx(
              () => LiterSelector(
                values: controller.quickSelectValues,
                selectedValue: controller.hasSelectedLiters.value ? controller.liters.value : null,
                onSelected: controller.selectLiters,
              ),
            ),
            const SizedBox(height: 12),
            _InputField(
              controller: controller.literController,
              label: AppStrings.enterLiters.tr,
              hint: '0.0',
              suffix: 'L',
            ),
            const SizedBox(height: 24),
            _SectionLabel(AppStrings.pricePerLiter.tr),
            const SizedBox(height: 8),
            _InputField(
              controller: controller.priceController,
              label: AppStrings.enterPrice.tr,
              hint: '60.0',
              prefix: '₹',
              suffix: '/L',
              readOnly: true,
            ),
            const SizedBox(height: 24),
            _TotalDisplay(controller: controller),
            const SizedBox(height: 32),
            _SaveButton(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  final AddEditController controller;
  const _DateSelector({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => InkWell(
        onTap: () => controller.pickDate(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
              const SizedBox(width: 12),
              Text(
                DateHelper.formatDate(controller.selectedDate.value),
                style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? prefix;
  final String? suffix;
final bool readOnly;
  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    this.prefix,
    this.suffix,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        suffixText: suffix,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}

class _TotalDisplay extends StatelessWidget {
  final AddEditController controller;
  const _TotalDisplay({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.total.tr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            Text(
              DateHelper.formatCurrency(controller.total.value),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final AddEditController controller;
  const _SaveButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: controller.isLoading.value
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text(
                  // controller.isEditing.value ? AppStrings.update.tr : AppStrings.save.tr,
                  "OK",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
        ),
      ),
    );
  }
}
