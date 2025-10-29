import 'package:flutter/material.dart';
import 'package:gemini_clone/controllers/setting_controller.dart';
import 'package:gemini_clone/controllers/theme_controller.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final SettingsController controller = Get.put(SettingsController());
  final ThemeController themeController = Get.find();
  // version
  String appVersion = "";

  @override
  void initState() {
    super.initState();
    loadVersion();
  }

  Future<void> loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = info.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Profile section
            ListTile(
              leading: const CircleAvatar(
                radius: 26,
                backgroundImage: NetworkImage(
                  "https://i.pravatar.cc/150?img=3",
                ), // demo avatar
              ),
              title: const Text(
                "Gul Ansari",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              subtitle: const Text("Hey there! I am using this app."),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Get.snackbar("Edit", "Profile edit tapped");
                },
              ),
            ),
            const Divider(),

            // Dark mode toggle
            SwitchListTile(
              title: const Text("Dark Mode"),
              secondary: const Icon(Icons.dark_mode),
              value: themeController.isDarkMode.value,
              onChanged: (value) => themeController.toggleTheme(value),
            ),

            // Notifications toggle
            SwitchListTile(
              title: const Text("Notifications"),
              secondary: const Icon(Icons.notifications),
              value: controller.notificationsEnabled.value,
              onChanged: controller.toggleNotifications,
            ),

            // Language selector
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text("Language"),
              subtitle: Text(controller.language.value),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                _showLanguageDialog(controller);
              },
            ),
            const Divider(),

            // About
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text("About"),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: "Zenith",
                  applicationVersion: appVersion.isEmpty
                      ? "Loading..."
                      : "version: $appVersion",

                  children: [
                    const Text(
                      "A simple chat application built with Flutter & Firestore.",
                    ),
                  ],
                );
              },
            ),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                Get.snackbar("Logout", "You have been logged out");
                // implement FirebaseAuth.instance.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(SettingsController controller) {
    Get.defaultDialog(
      title: "Choose Language",
      content: Column(
        children: [
          ListTile(
            title: const Text("English"),
            onTap: () {
              controller.changeLanguage("English");
              Get.back();
            },
          ),
          ListTile(
            title: const Text("Hindi"),
            onTap: () {
              controller.changeLanguage("Hindi");
              Get.back();
            },
          ),
          ListTile(
            title: const Text("Urdu"),
            onTap: () {
              controller.changeLanguage("Urdu");
              Get.back();
            },
          ),
        ],
      ),
    );
  }
}
