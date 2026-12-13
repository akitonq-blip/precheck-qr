import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/bienvenida_screen.dart';

const Color azulMarino = Color(0xFF0B2545);
const Color turquesa = Color(0xFF13A89E);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // El huésped usa una sesión anónima; el personal inicia sesión con correo
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
  runApp(const PreCheckApp());
}

const Color fondo = Color(0xFFF3F6FA);

ThemeData _tema() {
  final redondo = BorderRadius.circular(14);
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: azulMarino,
      primary: azulMarino,
      secondary: turquesa,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: fondo,
    appBarTheme: const AppBarTheme(
      backgroundColor: azulMarino,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: redondo, borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: redondo,
        borderSide: const BorderSide(color: Color(0xFFDDE3EC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: redondo,
        borderSide: const BorderSide(color: turquesa, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: redondo,
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE6EBF2)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: redondo),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: redondo),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: turquesa,
      foregroundColor: Colors.white,
    ),
  );
}

class PreCheckApp extends StatelessWidget {
  const PreCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PreCheck QR',
      debugShowCheckedModeBanner: false,
      theme: _tema(),
      home: const BienvenidaScreen(),
    );
  }
}
