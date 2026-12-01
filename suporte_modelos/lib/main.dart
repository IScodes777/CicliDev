import 'package:flutter/material.dart';

import 'abas/chat.dart';
import 'abas/modelos_page.dart';
import 'home.dart';

void main() {
  runApp(const EngenhariaSoftwareApp());
}

class EngenhariaSoftwareApp extends StatefulWidget {
  const EngenhariaSoftwareApp({super.key});

  @override
  State<EngenhariaSoftwareApp> createState() => _EngenhariaSoftwareAppState();
}

class _EngenhariaSoftwareAppState extends State<EngenhariaSoftwareApp> {

  @override
  Widget build(BuildContext context) {
    const fundoAzulEscuro = Color(0xFF0A1120);
    const superficieAzul = Color(0xFF111C33);
    const azulPrincipal = Color(0xFF2563EB);
    const azulClaro = Color(0xFF38BDF8);

    return MaterialApp(
      title: 'CicloDev',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: fundoAzulEscuro,
        colorScheme: const ColorScheme.dark(
          primary: azulPrincipal,
          onPrimary: Colors.white,
          secondary: azulClaro,
          onSecondary: Color(0xFF061024),
          surface: superficieAzul,
          onSurface: Color(0xFFE2E8F0),
          outline: Color(0xFF1E3A5F),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: fundoAzulEscuro,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: superficieAzul,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF1E3A5F)),
          ),
        ),
        useMaterial3: true,
      ),
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomePage(),
        '/model': (context) => const ModelosPage(),
        '/chat': (context) => const ChatPage(),
      },
    );
  }
}