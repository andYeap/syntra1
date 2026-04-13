import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Ganti file ini dengan hasil `flutterfire configure`.
/// Selama placeholder ini dipakai, login Google/Phone akan dinonaktifkan.
class DefaultFirebaseOptions {
  static const bool isConfigured = true;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'Platform ini belum dikonfigurasi untuk Firebase.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'replace-me',
    appId: 'replace-me',
    messagingSenderId: 'replace-me',
    projectId: 'replace-me',
    authDomain: 'replace-me.firebaseapp.com',
    storageBucket: 'replace-me.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA8bpsgybQQJEjCgD8Pwe9dKVSPHmEn51E',
    appId: '1:171756294906:android:1a5f8d6a7ae6b97fa16f43',
    messagingSenderId: '171756294906',
    projectId: 'syntra-9107d',
    storageBucket: 'syntra-9107d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBeNX6KkNDFmm_ehvlqyfilJtfUaaAsq9g',
    appId: '1:171756294906:ios:d71fa2c1e4211c30a16f43',
    messagingSenderId: '171756294906',
    projectId: 'syntra-9107d',
    storageBucket: 'syntra-9107d.firebasestorage.app',
    iosBundleId: 'com.syntra.erpFlutter',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDqCKUKFzu1499LIMa3LdA_C02IdvYaxY8',
    appId: '1:171756294906:web:e9b7381a0eb6a9a3a16f43',
    messagingSenderId: '171756294906',
    projectId: 'syntra-9107d',
    authDomain: 'syntra-9107d.firebaseapp.com',
    storageBucket: 'syntra-9107d.firebasestorage.app',
    measurementId: 'G-EQ7R0R2XLM',
  );
}
