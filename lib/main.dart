import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth_screen.dart';
import 'screens/mode_selector_screen.dart';

// CONFIGURACIÓN GLOBAL - Centralizada para facilitar cambios
class AppConfig {
  // Nueva API Key de Gemini (Verificada en imagen image_81f489.png)
  static const String geminiApiKey = 'AIzaSyCCF9YZE0WCMcpQhxToeTe_WHSQS4E8_jU';
  
  // Credenciales de Supabase
  static const String supabaseUrl = 'https://uwnkivrxsegedyrsckvb.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_60nTUsUR3AYcPVeHpWdubw_Ap27QvWZ';
}

void main() async {
  // 1. Aseguramos que los canales nativos estén listos
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Inicializamos Supabase (Importante: URL sin /rest/v1/)
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  runApp(const CareAIApp());
}

class CareAIApp extends StatelessWidget {
  const CareAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CARE AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Color Lavanda/Indigo para una interfaz calmada y empática
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9FA8DA),
          primary: const Color(0xFF5C6BC0),
        ),
        useMaterial3: true,
        // Estilo global para botones
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      
      // 3. Control de sesión inicial
      // Si el usuario ya está logueado, entra directo al Selector de Modo
      home: Supabase.instance.client.auth.currentSession == null 
          ? const AuthScreen() 
          : ModeSelectorScreen(userName: Supabase.instance.client.auth.currentUser?.userMetadata?['full_name'] ?? 'Amigo/a'),

      // 4. Definición de rutas para navegación segura
      routes: {
        '/login': (context) => const AuthScreen(),
        '/home': (context) => ModeSelectorScreen(userName: Supabase.instance.client.auth.currentUser?.userMetadata?['full_name'] ?? 'Amigo/a'),
      },
    );
  }
}