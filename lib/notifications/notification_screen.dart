import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gemini_clone/controllers/notifications_controller.dart';
import 'package:get/get.dart';

class NoticicationScreen extends StatefulWidget {
  const NoticicationScreen({super.key});

  @override
  State<NoticicationScreen> createState() => _NoticicationScreenState();
}

class _NoticicationScreenState extends State<NoticicationScreen>
    with TickerProviderStateMixin {
  final notificationController = Get.put(NotificationController());
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    notificationController.initFCM();
    notificationController.initLocalNotification();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildNotificationScreen();
  }

  Widget _buildNotificationScreen() {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text("Notifications"),

        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),

            child: CupertinoButton(
              padding: const EdgeInsets.all(8),
              onPressed: () => notificationController.sendTestNotification(),
              child: const Icon(
                CupertinoIcons.add_circled,
                size: 24,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Obx(() => _buildNotificationContent()),
      ),
    );
  }

  Widget _buildNotificationContent() {
    if (notificationController.notifications.isEmpty) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Header section
          Container(
            padding: const EdgeInsets.all(16),
            // decoration: BoxDecoration(
            //   color: CupertinoColors.systemBackground.resolveFrom(context),
            //   borderRadius: const BorderRadius.only(
            //     topLeft: Radius.circular(12),
            //     topRight: Radius.circular(12),
            //   ),
            // ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    // color: CupertinoColors.systemBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    CupertinoIcons.bell_fill,
                    // color: CupertinoColors.systemBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  "${notificationController.notifications.length} Notifications",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    // color: CupertinoColors.label,
                  ),
                ),
                const Spacer(),
                Text(
                  "Recent",
                  style: TextStyle(
                    fontSize: 14,
                    // color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),

          // Notification Items
          Container(
            decoration: BoxDecoration(
              // color: CupertinoColors.systemBackground.resolveFrom(context),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: notificationController.notifications.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                // color: CupertinoColors.separator.resolveFrom(context),
                indent: 60,
              ),
              itemBuilder: (context, index) => _buildNotificationItem(index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  CupertinoColors.systemBlue,
                  CupertinoColors.systemPurple,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              CupertinoIcons.app_fill,
              // color: CupertinoColors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Notification Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      "Zenith",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        // color: CupertinoColors.label,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "now",
                      style: TextStyle(
                        fontSize: 13,
                        // color: CupertinoColors.secondaryLabel.resolveFrom(
                        //   context,
                        // ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  notificationController.notifications[index],
                  style: TextStyle(
                    fontSize: 14,
                    // color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    height: 1.3,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Unread indicator
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(left: 8, top: 4),
            decoration: const BoxDecoration(
              color: CupertinoColors.systemBlue,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(32),
      // decoration: BoxDecoration(
      //   color: CupertinoColors.systemBackground.resolveFrom(context),
      //   borderRadius: BorderRadius.circular(16),
      // ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              // color: CupertinoColors.systemGrey6.resolveFrom(context),
              shape: BoxShape.circle,
            ),
            child: Icon(
              CupertinoIcons.bell_slash,
              size: 40,
              // color: CupertinoColors.systemGrey.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "No Notifications",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.label.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "When you receive notifications, they'll appear here.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              // color: CupertinoColors.secondaryLabel.resolveFrom(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          CupertinoButton.filled(
            onPressed: () => notificationController.sendTestNotification(),
            borderRadius: BorderRadius.circular(12),
            child: const Text(
              "Send Test Notification",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
