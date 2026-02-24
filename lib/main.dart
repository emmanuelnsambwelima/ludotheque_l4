import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart'; // INDISPENSABLE pour StreamBuilder
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// Importations de nos fichiers
import 'providers/item_provider.dart';
import 'services/auth_service.dart';
import 'firebase_options.dart'; 
import 'views/login_screen.dart';
import 'views/home_screen.dart'; // AJOUTÉ : Pour pouvoir afficher l'accueil

void main() async {
  // Indispensable pour Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialisation avec tes options manuelles
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    MultiProvider(
      providers: [
        // On rend notre ItemProvider disponible partout
        ChangeNotifierProvider(create: (_) => ItemProvider()),
        // On met à disposition notre service d'authentification
        Provider<AuthService>(create: (_) => AuthService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ma Ludothèque',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      // ON REMPLACE "home: const LoginScreen()" PAR LE FLUX DYNAMIQUE :
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Si snapshot.hasData est vrai, Firebase a trouvé un utilisateur connecté
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // Sinon, on affiche l'écran de login
          return const LoginScreen();
        },
      ),
    );
  }
}