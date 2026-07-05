import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:empower/core/constants/app_constants.dart';

class SettingsController extends GetxController {
  late Box _box;

  final RxBool isDarkMode = false.obs;
  final RxDouble shakeSensitivity = AppConstants.defaultShakeThreshold.obs;
  final RxString languageCode = 'en'.obs;
  final RxBool backgroundServiceEnabled = true.obs;
  final RxBool offlineSmsFallbackEnabled = true.obs;

  @override
  void onInit() async {
    super.onInit();
    _box = await Hive.openBox(AppConstants.hiveSettingsBox);
    isDarkMode.value = _box.get('isDarkMode', defaultValue: false);
    shakeSensitivity.value = _box.get('shakeSensitivity', defaultValue: AppConstants.defaultShakeThreshold);
    languageCode.value = _box.get('languageCode', defaultValue: 'en');
    backgroundServiceEnabled.value = _box.get('backgroundServiceEnabled', defaultValue: true);
    offlineSmsFallbackEnabled.value = _box.get('offlineSmsFallbackEnabled', defaultValue: true);
  }

  void toggleDarkMode(bool value) {
    isDarkMode.value = value;
    _box.put('isDarkMode', value);
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  void setShakeSensitivity(double value) {
    shakeSensitivity.value = value;
    _box.put('shakeSensitivity', value);
  }

  void setLanguage(String code) {
    languageCode.value = code;
    _box.put('languageCode', code);
  }

  void toggleBackgroundService(bool value) {
    backgroundServiceEnabled.value = value;
    _box.put('backgroundServiceEnabled', value);
  }

  void toggleOfflineSmsFallback(bool value) {
    offlineSmsFallbackEnabled.value = value;
    _box.put('offlineSmsFallbackEnabled', value);
  }
}
