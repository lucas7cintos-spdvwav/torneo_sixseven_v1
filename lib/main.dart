// ============================================================
// ARCHIVO PRINCIPAL: main.dart
// Punto de entrada de la aplicación TorneoSixSeven.
// Solo configura la app y muestra la pantalla principal.
// ============================================================

import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const TorneoSixSevenApp());
}

// Widget raíz de la aplicación (StatelessWidget porque no cambia)
class TorneoSixSevenApp extends StatelessWidget {
  const TorneoSixSevenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TorneoSixSeven',
      debugShowCheckedModeBanner: false, // Oculta la cinta "DEBUG"

      // Tema general de la app
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),

      // Pantalla de inicio
      home: const HomeScreen(),
    );
  }
}
