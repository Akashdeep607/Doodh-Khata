import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_strings.dart';
import '../helpers/date_helper.dart';
import '../localization/translation_keys.dart';
import '../models/milk_entry_model.dart';
import '../models/month_model.dart';
import '../services/firestore_service.dart';
import '../services/tts_service.dart';
import 'auth_controller.dart';

class AddEditController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();
  TtsService get _tts => Get.find<TtsService>();

  final TextEditingController literController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxDouble liters = 0.0.obs;
  final RxDouble pricePerLiter = 60.0.obs;
  final RxDouble total = 0.0.obs;
  final RxBool isLoading = false.obs;
  final RxBool isEditing = false.obs;
  final RxBool hasSelectedLiters = false.obs;

  MilkEntry? _existingEntry;
  MonthModel? _month;
  Set<String> _disabledDates = {};

  final List<double> quickSelectValues = [
    0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0
  ];

  @override
  void onInit() {
    super.onInit();
    _parseArguments();
    _loadDefaultPrice();
    _loadDisabledDates();
    literController.addListener(_onLiterTextChanged);
    priceController.addListener(_onPriceTextChanged);
  }

  @override
  void onReady() {
    super.onReady();
    final greeting = isEditing.value
        ? TrKeys.ttsEditGreeting.tr
        : TrKeys.ttsAddGreeting.tr;
    _tts.speak(greeting);
  }

  void _parseArguments() {
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      _month = args['month'] as MonthModel?;
      _existingEntry = args['entry'] as MilkEntry?;
    }

    if (_existingEntry != null) {
      isEditing.value = true;
      hasSelectedLiters.value = true;
      selectedDate.value = _existingEntry!.date;
      liters.value = _existingEntry!.liters;
      pricePerLiter.value = _existingEntry!.pricePerLiter;
      literController.text = _existingEntry!.liters.toString();
      priceController.text = _existingEntry!.pricePerLiter.toString();
      _recalcTotal();
    } else if (_month != null) {
      final now = DateTime.now();
      final isCurrentMonth =
          _month!.year == now.year && _month!.month == now.month;
      if (isCurrentMonth) {
        selectedDate.value = DateTime(now.year, now.month, now.day);
      } else {
        final lastDay = DateTime(_month!.year, _month!.month + 1, 0).day;
        selectedDate.value = DateTime(_month!.year, _month!.month, lastDay);
      }
    }
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadDisabledDates() async {
    final uid = _authController.userId;
    final mId = _month?.id ?? DateHelper.monthId(selectedDate.value);
    try {
      final dates = await _firestoreService.getEntryDatesForMonth(uid, mId);
      _disabledDates = dates.map(_dateKey).toSet();
      if (_existingEntry != null) {
        _disabledDates.remove(_dateKey(_existingEntry!.date));
      }
      // Auto-shift the default date if it's already taken
      if (!isEditing.value &&
          _disabledDates.contains(_dateKey(selectedDate.value))) {
        selectedDate.value =
            _safeInitialDate(selectedDate.value, DateTime.now());
      }
    } catch (_) {}
  }

  Future<void> _loadDefaultPrice() async {
    if (_existingEntry != null) return;
    final uid = _authController.userId;
    try {
      final price = await _firestoreService.getDefaultPrice(uid);
      pricePerLiter.value = price;
      priceController.text = price.toString();
      _recalcTotal();
    } catch (_) {}
  }

  void _onLiterTextChanged() {
    final val = double.tryParse(literController.text) ?? 0.0;
    liters.value = val;
    _recalcTotal();
  }

  void _onPriceTextChanged() {
    final val = double.tryParse(priceController.text) ?? 0.0;
    pricePerLiter.value = val;
    _recalcTotal();
  }

  void _recalcTotal() {
    total.value = liters.value * pricePerLiter.value;
  }

  void selectLiters(double value) {
    hasSelectedLiters.value = true;
    liters.value = value;
    literController.text =
        value % 1 == 0 ? value.toInt().toString() : value.toString();
    _recalcTotal();
    final display =
        value % 1 == 0 ? value.toInt().toString() : value.toString();
    _tts.speak(TrKeys.ttsLitersSelected.trParams({'liters': display}));
  }

  Future<void> pickDate(BuildContext context) async {
    final now = DateTime.now();
    final initial = _safeInitialDate(selectedDate.value, now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: now,
      selectableDayPredicate: (day) =>
          !_disabledDates.contains(_dateKey(day)),
    );
    if (picked != null) selectedDate.value = picked;
  }

  DateTime _safeInitialDate(DateTime preferred, DateTime now) {
    if (preferred.isAfter(now)) preferred = now;
    var candidate =
        DateTime(preferred.year, preferred.month, preferred.day);
    final floor = DateTime(2020);
    while (_disabledDates.contains(_dateKey(candidate)) &&
        candidate.isAfter(floor)) {
      candidate = candidate.subtract(const Duration(days: 1));
    }
    return candidate;
  }

  Future<void> save() async {
    final literVal = double.tryParse(literController.text) ?? liters.value;
    final priceVal =
        double.tryParse(priceController.text) ?? pricePerLiter.value;

    if (!hasSelectedLiters.value && literController.text.trim().isEmpty) {
      _tts.speak(TrKeys.ttsLitersMissing.tr);
      Get.snackbar(
        TrKeys.validLiters.tr,
        '',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (literVal < 0) {
      _tts.speak(TrKeys.ttsLitersMissing.tr);
      Get.snackbar(
        TrKeys.validLiters.tr,
        '',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (priceVal <= 0) {
      Get.snackbar(
        TrKeys.validPrice.tr,
        '',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (!isEditing.value &&
        _disabledDates.contains(_dateKey(selectedDate.value))) {
      _tts.speak(TrKeys.ttsDateExists.tr);
      Get.snackbar(
        TrKeys.dateAlreadyExists.tr,
        '',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;
    try {
      final uid = _authController.userId;
      final date = selectedDate.value;
      final mId = DateHelper.monthId(date);

      if (isEditing.value && _existingEntry != null) {
        final updated = MilkEntry(
          id: _existingEntry!.id,
          userId: uid,
          date: date,
          liters: literVal,
          pricePerLiter: priceVal,
          monthId: mId,
        );
        await _firestoreService.updateEntry(uid, _existingEntry!, updated);
      } else {
        final entry = MilkEntry(
          id: '',
          userId: uid,
          date: date,
          liters: literVal,
          pricePerLiter: priceVal,
          monthId: mId,
        );
        await _firestoreService.addEntry(uid, entry);
      }

      _tts.speak(isEditing.value
          ? TrKeys.ttsRecordUpdated.tr
          : TrKeys.ttsRecordSaved.tr);
      Get.back();
      Get.snackbar(
        isEditing.value
            ? TrKeys.recordUpdated.tr
            : TrKeys.milkAdded.tr,
        isEditing.value
            ? TrKeys.milkUpdatedFor.trParams({
                'litersL': '${literVal}L',
                'date': DateHelper.formatDate(date),
              })
            : TrKeys.milkAddedFor.trParams({
                'litersL': '${literVal}L',
                'date': DateHelper.formatDate(date),
              }),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        AppStrings.errorOccurred.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    literController.dispose();
    priceController.dispose();
    super.onClose();
  }
}
