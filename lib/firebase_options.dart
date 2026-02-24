import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD4yEbwTfy3cz43gQehVq5S5ylfo2PBM54',
    authDomain: 'projet-ludotheque-l4.firebaseapp.com',
    projectId: 'projet-ludotheque-l4',
    storageBucket: 'projet-ludotheque-l4.firebasestorage.app',
    messagingSenderId: '130546578299',
    appId: '1:130546578299:web:2426a4d3aa3d7b44d983de',
  );
}