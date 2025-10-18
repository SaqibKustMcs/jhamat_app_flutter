// import 'package:chat_app/Controller/appControllers.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:get/get.dart';
//
// class AuthServices {
//   AppController appController = Get.find<AppController>();
//   FirebaseAuth _auth = FirebaseAuth.instance;
//
//   Future<void> signUp({required String email, required String password}) async {
//     try {
//       final UserCredential userCredential =
//           await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//       print("Signin successful: ${userCredential.user?.email}");
//       // Navigate to the next screen or perform desired action
//     } catch (e) {
//       print("sign in failed: $e");
//       // Handle login error
//     }
//   }
//
//   Future<void> login({required String email, required String password}) async {
//     try {
//       final UserCredential userCredential =
//           await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//       User? user = FirebaseAuth.instance.currentUser;
//
//       if (user != null) {
//         String? idToken = await user.getIdToken();
//         appController.firebaseToken2.value = idToken!;
//
//         print("firebaseUser Token: $idToken");
//       } else {
//         print("No user is currently signed in.");
//       }
//       print("Login successful: ${userCredential.user?.email}");
//       // Navigate to the next screen or perform desired action
//     } catch (e) {
//       print("Login failed: $e");
//       // Handle login error
//     }
//   }
// }
