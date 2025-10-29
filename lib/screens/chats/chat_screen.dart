// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:gemini_clone/controllers/gemini_controller.dart';
import 'package:gemini_clone/controllers/login_controller.dart';
import 'package:gemini_clone/notifications/notification_screen.dart';
import 'package:gemini_clone/screens/chats/history_screen.dart';
import 'package:gemini_clone/screens/profile_screen.dart';
import 'package:gemini_clone/screens/setting_screen.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  //6000860008
  final loginController = Get.put(LoginController());
  final geminiController = Get.put(GeminiController());
  final Gemini _gemini = Gemini.instance;
  final ChatUser _currentUser = ChatUser(id: '0', firstName: 'User');
  final ChatUser _geminiUser = ChatUser(id: '1', firstName: 'Gemini');

  List<ChatMessage> _messages = [];

  int _selectedIndex = 1;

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
  // other users

  @override
  Widget build(BuildContext context) {
    var user = loginController.firebaseUser.value;
    return Scaffold(
      appBar: AppBar(
        title: Text('Zenith'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GestureDetector(
              onTap: () {
                if (user != null) {
                  Get.dialog(
                    Dialog(
                      backgroundColor: Colors.white,
                      elevation: 8,
                      insetPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: Get.height * 0.6,
                          minWidth: Get.width * 0.5,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                  horizontal: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 20),

                                    // Current User
                                    Center(
                                      child: Column(
                                        children: [
                                          CircleAvatar(
                                            radius: 35,
                                            backgroundImage:
                                                user.photoURL != null
                                                ? NetworkImage(user.photoURL!)
                                                : null,
                                            backgroundColor:
                                                Colors.grey.shade300,
                                            child: user.photoURL == null
                                                ? const Icon(
                                                    Icons.person,
                                                    size: 35,
                                                    color: Colors.white,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            user.displayName ?? "No Name",
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            user.email ?? "No Email",
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    // Manage Account Button
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                          color: Colors.grey.shade400,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                      onPressed: () {
                                        Get.back();
                                      },
                                      child: const Text(
                                        "Manage your Google Account",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 22),
                                    const Divider(),

                                    // Other Accounts
                                    // ...otherUsers.map(
                                    //   (u) =>
                                    // ListTile(
                                    //   onTap: () {
                                    //
                                    //     Get.back();
                                    //   },
                                    //   // leading: CircleAvatar(
                                    //   //   backgroundImage: u.photoURL != null
                                    //   //       ? NetworkImage(u.photoURL!)
                                    //   //       : null,
                                    //   //   backgroundColor:
                                    //   //       Colors.grey.shade400,
                                    //   //   child: u.photoURL == null
                                    //   //       ? const Icon(
                                    //   //           Icons.person,
                                    //   //           color: Colors.white,
                                    //   //         )
                                    //   //       : null,
                                    //   // ),
                                    //   title: Text(
                                    //     ' u.displayName ?? "No Name"',
                                    //     style: const TextStyle(
                                    //       fontWeight: FontWeight.w500,
                                    //     ),
                                    //   ),
                                    //   subtitle: Text(
                                    //     'u.email ?? ""',
                                    //     style: const TextStyle(
                                    //       fontSize: 13,
                                    //       color: Colors.black54,
                                    //     ),
                                    //   ),
                                    // ),

                                    // Add Another Account
                                    ListTile(
                                      onTap: () {
                                        Get.back();
                                      },
                                      leading: const Icon(
                                        Icons.add_circle_outline,
                                        color: Colors.black87,
                                      ),
                                      title: const Text("Add another account"),
                                    ),

                                    // Sign Out
                                    ListTile(
                                      onTap: () async {
                                        loginController.signOut();
                                        Get.back();
                                      },
                                      leading: const Icon(
                                        Icons.logout,
                                        color: Colors.red,
                                      ),
                                      title: const Text(
                                        "Sign out",
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    // Close Button
                                    Center(
                                      child: TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text(
                                          "Close",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Footer (Privacy & Terms)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),

                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 16,
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      final url = Uri.parse(
                                        "https://policies.google.com/privacy",
                                      );
                                      if (await canLaunchUrl(url)) {
                                        await launchUrl(
                                          url,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      }
                                    },
                                    child: const Text(
                                      "Privacy Policy",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () async {
                                      final url = Uri.parse(
                                        "https://policies.google.com/terms",
                                      );
                                      if (await canLaunchUrl(url)) {
                                        await launchUrl(
                                          url,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      }
                                    },
                                    child: const Text(
                                      "Terms of Service",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else {
                  _showGoogleSignInDialog(context);
                }
              },
              child: CircleAvatar(
                backgroundImage: user?.photoURL != null
                    ? NetworkImage(user!.photoURL!)
                    : null,
                child: user?.photoURL == null ? const Icon(Icons.person) : null,
              ),
            ),
          ),
        ],
      ),
      //-------------------drawer--------------------
      drawer: NavigationDrawer(
        selectedIndex: _selectedIndex,

        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);

          switch (index) {
            case 0:
              // Get.to(() => const ());
              break;
            case 1:
              Get.to(() => const ChatsScreen());
              break;
            case 2:
              Get.to(() => ChatHistoryScreen());
              break;
            case 3:
              Get.to(() => const ProfileScreen());
              break;
            case 4:
              Get.to(() => const NoticicationScreen());
              break;
            case 5:
              Get.to(() => const SettingScreen());
              break;
          }
        },
        // ------------footer---------
        footer: Text(
          appVersion.isEmpty ? "Loading..." : "version: $appVersion",
          style: TextStyle(fontSize: 10),
        ),
        children: [
          SizedBox(height: 15),
          //---------------drawer header----------------
          DrawerHeader(child: Center(child: Text(''))),
          //////
          const NavigationDrawerDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: Text('New Chat'),
          ),
          Divider(),
          const NavigationDrawerDestination(
            icon: Icon(Icons.message),
            label: Text('Messages'),
          ),
          const NavigationDrawerDestination(
            icon: Icon(Icons.history),
            label: Text('History'),
          ),
          const NavigationDrawerDestination(
            icon: Icon(Icons.account_circle),
            label: Text('Profile'),
          ),
          const NavigationDrawerDestination(
            icon: Icon(Icons.notifications),
            label: Text('Notifications'),
          ),
          const NavigationDrawerDestination(
            icon: Icon(Icons.settings),
            label: Text('Settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          Flexible(child: SizedBox(height: Get.height)),
          _messages.isEmpty
              ? Expanded(
                  child: Center(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                        children: [
                          const TextSpan(text: "Welcome to "),
                          TextSpan(
                            text: " Zenith 💬",
                            style: const TextStyle(
                              fontSize: 19, // larger font for Zenith
                              color: Colors.indigo, // optional: different color
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(
                            text: "\nStart a conversation by typing below.",
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          Expanded(
            child: DashChat(
              currentUser: _currentUser,
              messages: _messages,
              onSend: _handleMessage,
              inputOptions: InputOptions(
                trailing: [
                  IconButton(
                    icon: const Icon(Icons.image),
                    onPressed: _pickImage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  ////
  ///

  /// Handles sending user messages and Gemini responses
  void _handleMessage(ChatMessage chatMessage) {
    setState(() => _messages = [chatMessage, ..._messages]);

    // ✅ Save user message
    geminiController.saveMessageToFirestore(chatMessage);

    final text = chatMessage.text;
    final images = chatMessage.medias?.isNotEmpty == true
        ? [File(chatMessage.medias!.first.url).readAsBytesSync()]
        : null;

    StringBuffer buffer = StringBuffer();

    _gemini
        .streamGenerateContent(text, images: images)
        .listen(
          (event) {
            final response =
                event.content?.parts
                    ?.whereType<TextPart>()
                    .map((part) => part.text)
                    .join('') ??
                '';

            if (response.trim().isEmpty) return;

            buffer.write(response); // keep building full Gemini reply

            final last = _messages.firstOrNull;
            if (last != null && last.user.id == _geminiUser.id) {
              // Update Gemini's last response live
              setState(() {
                _messages[0] = ChatMessage(
                  user: last.user,
                  createdAt: last.createdAt,
                  text: last.text + response,
                );
              });
            } else {
              setState(() {
                _messages = [
                  ChatMessage(
                    user: _geminiUser,
                    createdAt: DateTime.now(),
                    text: response,
                  ),
                  ..._messages,
                ];
              });
            }
          },
          onDone: () {
            // ✅ Save the full Gemini response only once when finished
            if (buffer.isNotEmpty) {
              geminiController.saveGeminiResponse(
                text: buffer.toString(),
                geminiUser: _geminiUser,
              );
            }
          },
        );
  }

  // picked image
  /// Picks an image and lets user add custom text before sending
  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final XFile? file = await showModalBottomSheet<XFile>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.camera_alt,
                    size: 40,
                    color: Colors.grey,
                  ),
                  onPressed: () async {
                    Navigator.pop(
                      // ignore: use_build_context_synchronously
                      ctx,
                      await picker.pickImage(source: ImageSource.camera),
                    );
                  },
                ),
                const Text("Camera"),
              ],
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.photo_library,
                    size: 40,
                    color: Colors.grey,
                  ),
                  onPressed: () async {
                    Navigator.pop(
                      // ignore: use_build_context_synchronously
                      ctx,
                      await picker.pickImage(source: ImageSource.gallery),
                    );
                  },
                ),
                const Text("Gallery"),
              ],
            ),
          ],
        ),
      ),
    );

    if (file != null) {
      // Ask user to enter custom text
      final TextEditingController textController = TextEditingController();
      final result = await showDialog<Map<String, dynamic>>(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Add a message"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.file(File(file.path), height: 120), // preview
              const SizedBox(height: 10),
              TextField(
                controller: textController,
                decoration: const InputDecoration(
                  hintText: "Enter your message...",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx, {"text": textController.text, "file": file});
              },
              child: const Text("Send"),
            ),
          ],
        ),
      );

      if (result != null) {
        _handleMessage(
          ChatMessage(
            user: _currentUser,
            createdAt: DateTime.now(),
            text: result["text"] ?? '',
            medias: [
              ChatMedia(
                url: (result["file"] as XFile).path,
                fileName: '',
                type: MediaType.image,
              ),
            ],
          ),
        );
      }
    }
  }

  // signin
  void _showGoogleSignInDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // Title
                const Text(
                  "Choose an account",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Subtitle
                const Text(
                  "to continue",
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Add another account
                ListTile(
                  onTap: () {
                    loginController.initGoogleSignIn();
                    Get.back();
                  },
                  leading: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.black87,
                  ),
                  title: const Text("Add account"),
                ),

                const SizedBox(height: 10),
                const Divider(height: 1),

                // Cancel
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ////////
}

// import 'package:dash_chat_2/dash_chat_2.dart';
// import 'package:flutter/material.dart';
// import 'package:gemini_clone/controllers/gemini_controller.dart';
// import 'package:gemini_clone/screens/history_screen.dart';
// import 'package:gemini_clone/screens/profile_screen.dart';
// import 'package:gemini_clone/screens/setting_screen.dart';
// import 'package:get/get.dart';
// import 'package:package_info_plus/package_info_plus.dart';

// class ChatsScreen extends StatefulWidget {
//   const ChatsScreen({super.key});

//   @override
//   State<ChatsScreen> createState() => _ChatsScreenState();
// }

// class _ChatsScreenState extends State<ChatsScreen> {
//   final GeminiController controller = Get.put(GeminiController());

//   //
//   int _selectedIndex = 1;

//   // version
//   String appVersion = "";

//   @override
//   void initState() {
//     super.initState();
//     _loadVersion();
//   }

//   Future<void> _loadVersion() async {
//     final info = await PackageInfo.fromPlatform();
//     setState(() {
//       appVersion = info.version;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     var user = controller.loginController.firebaseUser.value;
//     return Scaffold(
//       //---------------appBar----------------------------
//       appBar: AppBar(
//         title: const Text('Chat Bot'),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             child: GestureDetector(
//               onTap: () {
//                 if (user != null) {
//                   Get.dialog(
//                     AlertDialog(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       titlePadding: EdgeInsets.zero,
//                       title: Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: const BoxDecoration(
//                           color: Colors.blueAccent,
//                           borderRadius: BorderRadius.vertical(
//                             top: Radius.circular(20),
//                           ),
//                         ),
//                         child: const Center(
//                           child: Text(
//                             "User Details",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       content: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           CircleAvatar(
//                             radius: 45,
//                             backgroundImage: user.photoURL != null
//                                 ? NetworkImage(user.photoURL!)
//                                 : null,
//                             backgroundColor: Colors.blue.shade200,
//                             child: user.photoURL == null
//                                 ? const Icon(
//                                     Icons.person,
//                                     size: 45,
//                                     color: Colors.white,
//                                   )
//                                 : null,
//                           ),
//                           const SizedBox(height: 16),
//                           Text(
//                             user.displayName ?? "No Name",
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           const SizedBox(height: 6),
//                           Text(
//                             user.email ?? "No Email",
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.grey[700],
//                             ),
//                           ),
//                         ],
//                       ),
//                       actionsAlignment: MainAxisAlignment.spaceBetween,
//                       actions: [
//                         TextButton.icon(
//                           onPressed: () {
//                             controller.loginController.signOut();
//                             Get.back();
//                           },
//                           icon: const Icon(Icons.logout, color: Colors.red),
//                           label: const Text(
//                             "Logout",
//                             style: TextStyle(color: Colors.red),
//                           ),
//                         ),
//                         ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                           onPressed: () => Get.back(),
//                           child: const Text("Close"),
//                         ),
//                       ],
//                     ),
//                   );
//                 } else {
//                   controller.showGoogleSignInDialog(context);
//                 }
//               },
//               child: CircleAvatar(
//                 backgroundImage: user?.photoURL != null
//                     ? NetworkImage(user!.photoURL!)
//                     : null,
//                 child: user?.photoURL == null ? const Icon(Icons.person) : null,
//               ),
//             ),
//           ),
//         ],
//       ),

//       //-------------------drawer--------------------
//       drawer: NavigationDrawer(
//         selectedIndex: _selectedIndex,
//         onDestinationSelected: (index) {
//           setState(() => _selectedIndex = index);

//           switch (index) {
//             case 0:
//               // Get.to(() => const ());
//               break;
//             case 1:
//               Get.to(() => const ChatsScreen());
//               break;
//             case 2:
//               Get.to(() => const HistoryScreen());
//               break;
//             case 3:
//               Get.to(() => const ProfileScreen());
//               break;
//             case 4:
//               Get.to(() => const SettingScreen());
//               break;
//           }
//         },
//         // ------------footer---------
//         footer: Text(
//           appVersion.isEmpty ? "Loading..." : "version: $appVersion",
//           style: TextStyle(fontSize: 10),
//         ),
//         children: [
//           SizedBox(height: 15),
//           //---------------drawer header----------------
//           DrawerHeader(child: Text('')),
//           //////
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.chat_bubble_outline),
//             label: Text('New Chat'),
//           ),
//           Divider(),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.message),
//             label: Text('Messages'),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.history),
//             label: Text('History'),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.account_circle),
//             label: Text('Profile'),
//           ),
//           const NavigationDrawerDestination(
//             icon: Icon(Icons.settings),
//             label: Text('Settings'),
//           ),
//         ],
//       ),
//       //-----------------------ui---------------------------
//       body: DashChat(
//         currentUser: controller.currentUser,
//         messages: controller.messages,
//         onSend: controller.handleMessage,
//         inputOptions: InputOptions(
//           trailing: [
//             IconButton(
//               icon: const Icon(Icons.image),
//               onPressed: () => controller.pickImage(context),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
