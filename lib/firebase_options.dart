import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCPjijl5bByI4FMQLj775bTc8OxthqCvcI',
    appId: '1:934874357608:web:7708b2a737230a8b8f00dd',
    messagingSenderId: '934874357608',
    projectId: 'sunnah-alarak',
    authDomain: 'firebaseapp.com',
    storageBucket: 'sunnah-alarak.firebasestorage.app',
    measurementId: 'G-CBCYEB0TES',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCPjijl5bByI4FMQLj775bTc8OxthqCvcI',
    appId: '1:934874357608:android:6781f90f5616d6a08f00dd',
    messagingSenderId: '934874357608',
    projectId: 'sunnah-alarak',
    storageBucket: 'sunnah-alarak.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCPjijl5bByI4FMQLj775bTc8OxthqCvcI',
    appId: '1:934874357608:web:7708b2a737230a8b8f00dd',
    messagingSenderId: '934874357608',
    projectId: 'sunnah-alarak',
    storageBucket: 'sunnah-alarak.firebasestorage.app',
  );
}
