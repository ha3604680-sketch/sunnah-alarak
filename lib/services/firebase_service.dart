import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

/// Initializes Firebase safely. When API keys are still placeholders, the app
/// enters preview mode with rich local seed data instead of crashing.
class FirebaseService {
  FirebaseService._();

  static bool isInitialized = false;

  static Future<void> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      isInitialized = false;
      return;
    }
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      isInitialized = true;
    } catch (_) {
      isInitialized = false;
    }
  }
}
