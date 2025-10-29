import 'package:get/get.dart';

class SettingsController extends GetxController {
  var darkMode = false.obs;
  var notificationsEnabled = true.obs;
  var language = "English".obs;

  void toggleDarkMode(bool value) => darkMode.value = value;
  void toggleNotifications(bool value) => notificationsEnabled.value = value;
  void changeLanguage(String value) => language.value = value;
}
