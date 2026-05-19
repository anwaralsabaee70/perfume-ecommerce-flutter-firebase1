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
      case TargetPlatform.macOS:
        return macos;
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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBKo1s3s-eTisLIG5O0pXalHNqENUo_mW4',
    appId: '1:630419232236:web:a363ab72f0b45c4df09cc9',
    messagingSenderId: '630419232236',
    projectId: 'perfume-ecommerce-flutter',
    authDomain: 'perfume-ecommerce-flutter.firebaseapp.com',
    storageBucket: 'perfume-ecommerce-flutter.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDgo0ODFVrnZhFGPaTcpGN_iw7CbWeWxII',
    appId: '1:630419232236:android:192f6a74c0d34cf6f09cc9',
    messagingSenderId: '630419232236',
    projectId: 'perfume-ecommerce-flutter',
    storageBucket: 'perfume-ecommerce-flutter.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBJ0b4H5yLTqU6tg2bmYsO4dv7sSuyI21g',
    appId: '1:630419232236:ios:1cf02723acbd1ddaf09cc9',
    messagingSenderId: '630419232236',
    projectId: 'perfume-ecommerce-flutter',
    storageBucket: 'perfume-ecommerce-flutter.firebasestorage.app',
    iosBundleId: 'com.luxury.perfumes.perfumeStore',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBJ0b4H5yLTqU6tg2bmYsO4dv7sSuyI21g',
    appId: '1:630419232236:ios:1cf02723acbd1ddaf09cc9',
    messagingSenderId: '630419232236',
    projectId: 'perfume-ecommerce-flutter',
    storageBucket: 'perfume-ecommerce-flutter.firebasestorage.app',
    iosBundleId: 'com.luxury.perfumes.perfumeStore',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBKo1s3s-eTisLIG5O0pXalHNqENUo_mW4',
    appId: '1:630419232236:web:b55e045e5b3cb5d6f09cc9',
    messagingSenderId: '630419232236',
    projectId: 'perfume-ecommerce-flutter',
    authDomain: 'perfume-ecommerce-flutter.firebaseapp.com',
    storageBucket: 'perfume-ecommerce-flutter.firebasestorage.app',
  );

}