import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:get/get.dart';

class GeminiController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save a single message to Firestore
  Future<void> saveMessageToFirestore(ChatMessage message) async {
    final docRef = _firestore
        .collection("chats") // main collection
        .doc("chat_1") // chat room / conversation id
        .collection("messages")
        .doc();

    await docRef.set({
      "id": docRef.id,
      "userId": message.user.id,
      "userName": message.user.firstName ?? "",
      "text": message.text,
      "createdAt": message.createdAt.millisecondsSinceEpoch,
      "mediaUrl": message.medias?.isNotEmpty == true
          ? message.medias!.first.url
          : null,
      "mediaType": message.medias?.isNotEmpty == true
          ? message.medias!.first.type.toString().split('.').last
          : null,
    });
  }

  /// Save the full Gemini response once streaming is complete
  Future<void> saveGeminiResponse({
    required String text,
    required ChatUser geminiUser,
  }) async {
    final docRef = _firestore
        .collection("chats")
        .doc("chat_1")
        .collection("messages")
        .doc();

    await docRef.set({
      "id": docRef.id,
      "userId": geminiUser.id,
      "userName": geminiUser.firstName ?? "Gemini",
      "text": text,
      "createdAt": DateTime.now().millisecondsSinceEpoch,
      "mediaUrl": null,
      "mediaType": null,
    });
  }
}

// import 'dart:io';

// import 'package:dash_chat_2/dash_chat_2.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_gemini/flutter_gemini.dart';
// import 'package:gemini_clone/controllers/login_controller.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';

// class GeminiController extends GetxController {
//   //

//   final loginController = Get.put(LoginController());
//   final Gemini _gemini = Gemini.instance;

//   final ChatUser currentUser = ChatUser(id: '0', firstName: 'User');
//   final ChatUser geminiUser = ChatUser(id: '1', firstName: 'Gemini');

//   RxList<ChatMessage> messages = <ChatMessage>[].obs;

//   /// Handles sending user messages and Gemini responses
//   void handleMessage(ChatMessage chatMessage) {
//     messages.insert(0, chatMessage);

//     final text = chatMessage.text;
//     final images = chatMessage.medias?.isNotEmpty == true
//         ? [File(chatMessage.medias!.first.url).readAsBytesSync()]
//         : null;

//     _gemini.streamGenerateContent(text, images: images).listen((event) {
//       final response =
//           event.content?.parts
//               ?.whereType<TextPart>()
//               .map((part) => part.text)
//               .join('') ??
//           '';

//       if (response.trim().isEmpty) return;

//       final last = messages.isNotEmpty ? messages.first : null;

//       if (last != null && last.user.id == geminiUser.id) {
//         // Update Gemini's last response
//         messages[0] = ChatMessage(
//           user: last.user,
//           createdAt: last.createdAt,
//           text: last.text + response,
//         );
//       } else {
//         // Add new Gemini message
//         messages.insert(
//           0,
//           ChatMessage(
//             user: geminiUser,
//             createdAt: DateTime.now(),
//             text: response,
//           ),
//         );
//       }
//     });
//   }

//   /// Picks an image, allows adding text, then sends
//   Future<void> pickImage(BuildContext context) async {
//     final picker = ImagePicker();

//     final XFile? file = await showModalBottomSheet<XFile>(
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (ctx) => Padding(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: [
//             Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 IconButton(
//                   icon: const Icon(
//                     Icons.camera_alt,
//                     size: 40,
//                     color: Colors.grey,
//                   ),
//                   onPressed: () async {
//                     Navigator.pop(
//                       ctx,
//                       await picker.pickImage(source: ImageSource.camera),
//                     );
//                   },
//                 ),
//                 const Text("Camera"),
//               ],
//             ),
//             Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 IconButton(
//                   icon: const Icon(
//                     Icons.photo_library,
//                     size: 40,
//                     color: Colors.grey,
//                   ),
//                   onPressed: () async {
//                     Navigator.pop(
//                       ctx,
//                       await picker.pickImage(source: ImageSource.gallery),
//                     );
//                   },
//                 ),
//                 const Text("Gallery"),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );

//     if (file != null) {
//       final textController = TextEditingController();

//       final result = await showDialog<Map<String, dynamic>>(
//         context: context,
//         builder: (ctx) => AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: const Text("Add a message"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Image.file(File(file.path), height: 120),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: textController,
//                 decoration: const InputDecoration(
//                   hintText: "Enter your message...",
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(ctx, null),
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(ctx, {"text": textController.text, "file": file});
//               },
//               child: const Text("Send"),
//             ),
//           ],
//         ),
//       );

//       if (result != null) {
//         handleMessage(
//           ChatMessage(
//             user: currentUser,
//             createdAt: DateTime.now(),
//             text: result["text"] ?? '',
//             medias: [
//               ChatMedia(
//                 url: (result["file"] as XFile).path,
//                 fileName: '',
//                 type: MediaType.image,
//               ),
//             ],
//           ),
//         );
//       }
//     }
//   }

//   /// Show Sign-in Dialog
//   void showGoogleSignInDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text("Sign in", textAlign: TextAlign.center),
//         content: const Text(
//           'Please sign in with your Google account to continue.',
//           textAlign: TextAlign.center,
//         ),
//         actions: [
//           ElevatedButton.icon(
//             onPressed: () {
//               loginController.initGoogleSignIn();
//               Get.back();
//             },
//             icon: const Icon(Icons.login),
//             label: const Text('Sign in with Google'),
//             style: ElevatedButton.styleFrom(
//               foregroundColor: Colors.white,
//               backgroundColor: Colors.teal,
//               minimumSize: const Size(double.infinity, 50),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
