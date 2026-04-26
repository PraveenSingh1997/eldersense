// Placeholder generated-style file.
//
// In a real project run:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
// and this file will be regenerated with your project's real keys.
//
// The stub below lets the app compile so tooling (static analysis, codegen)
// works out of the box.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return _web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _android;
      case TargetPlatform.iOS:
        return _ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are only configured for Android / iOS / Web. '
          'Run `flutterfire configure` to add other platforms.',
        );
    }
  }

  // Web — same project, run `flutterfire configure` to get the real web config.
  static const FirebaseOptions _web = FirebaseOptions(
    apiKey: 'AIzaSyC16kwpelnmdUBNVV2bSCyCSDEcQhdgJZ8',
    appId: '1:448121168542:web:000000000000000088d18f',
    messagingSenderId: '448121168542',
    projectId: 'fireapp-f1eaa',
    storageBucket: 'fireapp-f1eaa.firebasestorage.app',
    authDomain: 'fireapp-f1eaa.firebaseapp.com',
  );

  static const FirebaseOptions _android = FirebaseOptions(
    apiKey: 'AIzaSyC16kwpelnmdUBNVV2bSCyCSDEcQhdgJZ8',
    appId: '1:448121168542:android:ef4bdf7e8b0c1c3c88d18f',
    messagingSenderId: '448121168542',
    projectId: 'fireapp-f1eaa',
    storageBucket: 'fireapp-f1eaa.firebasestorage.app',
  );

  static const FirebaseOptions _ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: '448121168542',
    projectId: 'fireapp-f1eaa',
    storageBucket: 'fireapp-f1eaa.firebasestorage.app',
    iosBundleId: 'com.eldersense.app',
  );
}
