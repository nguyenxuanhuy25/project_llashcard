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
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyADUtGYILgMa3CQpVWMS7MyGJqRZW_kJdc',
    appId: '1:423026994714:android:3f1e4fc9ac32c507a5aba3',
    messagingSenderId: '423026994714',
    projectId: 'flashcard-classroom',
    storageBucket: 'flashcard-classroom.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyADUtGYILgMa3CQpVWMS7MyGJqRZW_kJdc',
    appId: '1:423026994714:ios:some_placeholder_id',
    messagingSenderId: '423026994714',
    projectId: 'flashcard-classroom',
    storageBucket: 'flashcard-classroom.firebasestorage.app',
    iosBundleId: 'com.example.mobile',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyADUtGYILgMa3CQpVWMS7MyGJqRZW_kJdc',
    appId:
        '1:423026994714:android:3f1e4fc9ac32c507a5aba3', // Using android ID as fallback for windows dev
    messagingSenderId: '423026994714',
    projectId: 'flashcard-classroom',
    storageBucket: 'flashcard-classroom.firebasestorage.app',
  );
}
