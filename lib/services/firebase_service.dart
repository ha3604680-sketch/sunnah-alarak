import 'package:firebase_core/firebase_core.dart';

class FirebaseService {
  FirebaseService._();

  static bool isInitialized = false;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      isInitialized = true;
    } catch (_) {
      isInitialized = false;
    }
  }
}
