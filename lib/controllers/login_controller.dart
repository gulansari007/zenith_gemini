import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Rx<User?> firebaseUser = Rx<User?>(null);

  StreamSubscription<GoogleSignInAuthenticationEvent>? _authEventsSub;

  @override
  void onInit() {
    super.onInit();
    initGoogleSignIn();
    firebaseUser.bindStream(_auth.authStateChanges());
  }

  Future<void> initGoogleSignIn() async {
    await _googleSignIn.initialize(
      clientId:
          "867891201054-qd09cvjth8s78vvebsss204u94u8pgjj.apps.googleusercontent.com", // Web client ID (from Firebase console)
    );

    // Listen to Google authentication events
    _authEventsSub = _googleSignIn.authenticationEvents.listen(
      (event) async {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          await _handleGoogleUser(event.user);
        } else if (event is GoogleSignInAuthenticationEventSignOut) {
          // ignore: avoid_print
          print("🚪 Signed out");
        }
      },
      onError: (error) {
        // ignore: avoid_print
        print("❌ Google Sign-In error: $error");
      },
    );

    // Try auto sign-in if possible
    Get.back();
    await GoogleSignIn.instance.attemptLightweightAuthentication();
    Get.back();
  }

  // Handle Google user -> Firebase login
  Future<void> _handleGoogleUser(GoogleSignInAccount user) async {
    final googleAuth = user.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    await _auth.signInWithCredential(credential);
    // ignore: avoid_print
    print("✅ Firebase signed in as ${_auth.currentUser?.displayName}");
  }

  // Trigger sign-out
  Future<void> signOut() async {
    await _googleSignIn.disconnect();
    await _auth.signOut();
  }

  @override
  void onClose() {
    _authEventsSub?.cancel();
    super.onClose();
  }

  //// other accounts
}
