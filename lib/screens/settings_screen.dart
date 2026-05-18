import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatelessWidget {
  final String userName;

  const SettingsScreen({super.key, required this.userName});

  // Lógica de validación y expulsión inmediata
  Future<void> _processDeleteAccount(BuildContext context, String password) async {
    try {
      final userEmail = Supabase.instance.client.auth.currentUser?.email;
      if (userEmail == null) return;

      // 1. Validamos la identidad (Re-autenticación)
      await Supabase.instance.client.auth.signInWithPassword(
        email: userEmail,
        password: password,
      );

      // 2. Ejecutamos la función SQL (RPC) que borra la cuenta en el servidor
      await Supabase.instance.client.rpc('delete_user_account');

      // 3. Forzamos el cierre de sesión local para borrar el Token
      await Supabase.instance.client.auth.signOut();
      
      if (context.mounted) {
        // 4. EXPULSIÓN TOTAL: Navegamos a la raíz y borramos el historial de pantallas
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Cuenta eliminada. Gracias por usar CARE AI."),
            backgroundColor: Color(0xFF5C6BC0),
          )
        );
      }
    } on AuthException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Contraseña incorrecta. Acción cancelada."),
            backgroundColor: Colors.red,
          )
        );
      }
    } catch (_) {
      debugPrint("Error al procesar salida");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        title: const Text("Ajustes de Perfil", 
          style: TextStyle(color: Color(0xFF5C6BC0), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF5C6BC0)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFF5C6BC0),
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(userName, 
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
            const Text("Usuario de CARE AI", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 45),
            
            _settingsCard(
              title: "Cerrar Sesión",
              icon: Icons.logout_rounded,
              color: const Color(0xFF5C6BC0),
              onTap: () async {
                await Supabase.instance.client.auth.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                }
              },
            ),
            
            const SizedBox(height: 15),
            
            _settingsCard(
              title: "Eliminar Cuenta y Datos",
              icon: Icons.delete_forever_rounded,
              color: Colors.redAccent,
              onTap: () => _confirmDelete(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsCard({required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 20),
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: color.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final TextEditingController passController = TextEditingController();
    bool obscurePassword = true; // Estado local para el ojito

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        // Usamos StatefulBuilder para que el ojito pueda cambiar el estado del diálogo
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              title: const Text("Confirmar Identidad", style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Ingresa tu contraseña para eliminar permanentemente tu cuenta."),
                  const SizedBox(height: 15),
                  TextField(
                    controller: passController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      hintText: "Contraseña",
                      filled: true,
                      fillColor: const Color(0xFFF0F2F5),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: const Color(0xFF5C6BC0),
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (passController.text.isNotEmpty) {
                      Navigator.pop(context); // Cierra el modal
                      _processDeleteAccount(context, passController.text);
                    }
                  },
                  child: const Text("ELIMINAR MI CUENTA"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}