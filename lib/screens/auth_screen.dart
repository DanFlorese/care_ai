import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'mode_selector_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController(); // Nombre para la personalización

  bool _isLoading = false;
  bool _isSignUp = false; 
  bool _obscurePassword = true;

  // Muestra mensajes de feedback (errores o éxito)
  void _showMsg(String text, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? Colors.red : const Color(0xFF5C6BC0),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Lógica principal de Autenticación
  Future<void> _handleAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    // Validaciones básicas
    if (email.isEmpty || password.isEmpty || (_isSignUp && name.isEmpty)) {
      _showMsg("Por favor, llena todos los campos", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isSignUp) {
        // --- PROCESO DE REGISTRO ---
        final AuthResponse res = await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
          data: {'full_name': name}, // Guardamos el nombre en los metadatos
        );
        
        if (res.session != null) {
          // Si el registro es exitoso, vamos al Home con bandera de Bienvenida
          _navigate(name, isFirstTime: true);
        }
      } else {
        // --- PROCESO DE LOGIN ---
        final AuthResponse res = await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
        
        // Recuperamos el nombre guardado previamente o usamos un genérico
        final String savedName = res.user?.userMetadata?['full_name'] ?? "Amigo/a";
        _navigate(savedName, isFirstTime: false);
      }
    } on AuthException catch (e) {
      _showMsg(e.message, isError: true);
    } catch (e) {
      _showMsg("Error inesperado: $e", isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Navegación unificada
  void _navigate(String userName, {required bool isFirstTime}) {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ModeSelectorScreen(
            userName: userName,
            isFirstTime: isFirstTime, // Esto activará la voz solo en el registro
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo de CARE AI
              Image.asset('assets/images/app_icon_care_ai.png', height: 100),
              const SizedBox(height: 20),
              
              Text(
                _isSignUp ? "¡Queremos conocerte!" : "Bienvenido de nuevo",
                style: const TextStyle(
                  fontSize: 26, 
                  fontWeight: FontWeight.bold, 
                  color: Color(0xFF5C6BC0)
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _isSignUp ? "Crea un espacio para ti" : "Inicia sesión para continuar",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // Campo de Nombre (Bonito y cálido)
              if (_isSignUp) ...[
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: "¿Cómo te gustaría que te llame?",
                    prefixIcon: const Icon(Icons.favorite_border, color: Color(0xFF5C6BC0)),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
              ],

              // Campo de Email
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Correo electrónico",
                  prefixIcon: const Icon(Icons.email_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15), 
                    borderSide: BorderSide.none
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Campo de Contraseña
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  prefixIcon: const Icon(Icons.lock_outline),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15), 
                    borderSide: BorderSide.none
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility, 
                      color: const Color(0xFF5C6BC0)
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Botón de Acción Principal
              _isLoading
                  ? const CircularProgressIndicator(color: Color(0xFF5C6BC0))
                  : ElevatedButton(
                      onPressed: _handleAuth,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5C6BC0),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        _isSignUp ? "COMENZAR MI VIAJE" : "INICIAR SESIÓN",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold, 
                          fontSize: 16
                        ),
                      ),
                    ),
              
              const SizedBox(height: 15),
              
              // Cambio entre Login y Registro
              TextButton(
                onPressed: () => setState(() {
                  _isSignUp = !_isSignUp;
                  _nameController.clear(); // Limpiamos al cambiar
                }),
                child: Text(
                  _isSignUp 
                      ? "¿Ya tienes cuenta? Inicia sesión" 
                      : "¿No tienes cuenta? Regístrate aquí",
                  style: const TextStyle(color: Color(0xFF5C6BC0)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}