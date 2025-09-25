// lib/firebase_options.dart
// This file contains your Firebase project keys. Keep it safe!

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

// Your Firebase configuration settings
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
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  //  REPLACE THESE PLACEHOLDER VALUES WITH YOURS FROM FIREBASE CONSOLE

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCgJMaUV8DC2i8gQY8kd4IeHslqtkhhje4",
    appId: "1:334444088361:web:ed904ffb14644faaeca038",
    messagingSenderId: "334444088361",
    projectId: "farm-inventory-kenya",
    authDomain: "farm-inventory-kenya.firebaseapp.com",
    storageBucket: "farm-inventory-kenya.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyCgJMaUV8DC2i8gQY8kd4IeHslqtkhhje4",
    appId: "1:334444088361:web:ed904ffb14644faaeca038",
    messagingSenderId: "334444088361",
    projectId: "farm-inventory-kenya",
    storageBucket: "farm-inventory-kenya.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyCgJMaUV8DC2i8gQY8kd4IeHslqtkhhje4",
    appId: "1:334444088361:web:ed904ffb14644faaeca038",
    messagingSenderId: "334444088361",
    projectId: "farm-inventory-kenya",
    storageBucket: "farm-inventory-kenya.firebasestorage.app",
    iosBundleId: 'com.example.farmInventory',
  );
}
