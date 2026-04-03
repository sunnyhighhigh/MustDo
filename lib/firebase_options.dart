import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform {
    if (!isConfigured) {
      return null;
    }

    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return null;
    }
  }

  static const bool isConfigured = true;

  // Replace these placeholders by running:
  // flutterfire configure --project <your-firebase-project-id>
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAGx0E-S51z7zBkSRtA2NI3O4ANOmBv4P0',
    appId: '1:749029874444:web:34f0300fabc84c74274729',
    messagingSenderId: '749029874444',
    projectId: 'mustdo-38007',
    authDomain: 'mustdo-38007.firebaseapp.com',
    storageBucket: 'mustdo-38007.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBZd6c_l-K-FqCx2xGMZmkPBeqz9V7Pxt4',
    appId: '1:749029874444:android:b0d034e9785ffd71274729',
    messagingSenderId: '749029874444',
    projectId: 'mustdo-38007',
    storageBucket: 'mustdo-38007.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    iosBundleId: 'com.example.mustDoApp',
    storageBucket: 'REPLACE_ME',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    iosBundleId: 'com.example.mustDoApp',
    storageBucket: 'REPLACE_ME',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    authDomain: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    authDomain: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME',
  );
}
