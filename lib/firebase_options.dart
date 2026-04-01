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
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase options are configured only for web in this project.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyClZrKGod5wEMJwFD__ZeZglbid1ywyO_M',
    appId: '1:541760652202:web:947a237885823729ce21d3',
    messagingSenderId: '541760652202',
    projectId: 'mbworkflow-8b9f6',
    authDomain: 'mbworkflow-8b9f6.firebaseapp.com',
    storageBucket: 'mbworkflow-8b9f6.firebasestorage.app',
    measurementId: 'G-VQB37YTEGH',
  );
}
