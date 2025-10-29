import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:gemini_clone/app_theme.dart';
import 'package:gemini_clone/contant.dart';
import 'package:gemini_clone/controllers/theme_controller.dart';
import 'package:gemini_clone/firebase_options.dart';
import 'package:gemini_clone/notifications/local_notifications.dart';
import 'package:gemini_clone/notifications/notification.dart';
import 'package:gemini_clone/screens/chats/chat_screen.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:timeago/timeago.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // gemini api key
  Gemini.init(apiKey: genimiKey);

  ///////
  timeago.setLocaleMessages('short', ShortMessages());

  // notifcations
  await NotificationServices.showNotification();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  //
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    // Show incoming call screen or local notification
  });
  //
  await LocalNotification.init();

  // hive
  Directory appDir = await getApplicationDocumentsDirectory();
  Hive.init(appDir.path);
  await Hive.openBox('myBox');

  // Listen for FCM token refresh
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmToken': newToken,
      });
    }
  });

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());
    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppThemes.lightTheme,
        darkTheme: AppThemes.darkTheme,
        themeMode: themeController.theme,

        home: ChatsScreen(),
      ),
    );
  }
}
