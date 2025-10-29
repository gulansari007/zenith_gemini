import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  var name = "".obs;
  var bio = "".obs;
  var email = "".obs;
  var phone = "".obs;
  var avatarUrl = "".obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  void fetchUserProfile() async {
    String uid = _auth.currentUser!.uid;

    firestore.collection("users").doc(uid).snapshots().listen((doc) {
      if (doc.exists) {
        name.value = doc["name"] ?? "";
        bio.value = doc["bio"] ?? "";
        email.value = doc["email"] ?? "";
        phone.value = doc["phone"] ?? "";
        avatarUrl.value =
            doc["avatarUrl"] ??
            "https://i.pravatar.cc/150?img=1"; // default avatar
      }
    });
  }
}
