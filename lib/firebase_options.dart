// File generated for med-tech Firebase project configuration.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA_v7z9RSvVyOK2pmKR7Q7EwcOtFOF3RiU',
    appId: '1:189272676916:web:ab8592a386d2961b7f4861',
    messagingSenderId: '189272676916',
    projectId: 'med-tech-2c81b',
    authDomain: 'med-tech-2c81b.firebaseapp.com',
    storageBucket: 'med-tech-2c81b.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA_v7z9RSvVyOK2pmKR7Q7EwcOtFOF3RiU',
    appId: '1:189272676916:android:ab8592a386d2961b7f4861',
    messagingSenderId: '189272676916',
    projectId: 'med-tech-2c81b',
    storageBucket: 'med-tech-2c81b.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA_v7z9RSvVyOK2pmKR7Q7EwcOtFOF3RiU',
    appId: '1:189272676916:ios:ab8592a386d2961b7f4861',
    messagingSenderId: '189272676916',
    projectId: 'med-tech-2c81b',
    storageBucket: 'med-tech-2c81b.firebasestorage.app',
    iosBundleId: 'com.medtech.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA_v7z9RSvVyOK2pmKR7Q7EwcOtFOF3RiU',
    appId: '1:189272676916:ios:ab8592a386d2961b7f4861',
    messagingSenderId: '189272676916',
    projectId: 'med-tech-2c81b',
    storageBucket: 'med-tech-2c81b.firebasestorage.app',
    iosBundleId: 'com.medtech.app',
  );
}
