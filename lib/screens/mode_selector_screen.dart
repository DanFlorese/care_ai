import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart'; // Importamos la voz
import 'chat_screen.dart';
import 'settings_screen.dart';

class ModeSelectorScreen extends StatefulWidget {
  final String userName;
  final bool isFirstTime; // Bandera para saber si acaba de registrarse

  const ModeSelectorScreen({
    super.key, 
    required this.userName, 
    this.isFirstTime = false
  });

  @override
  State<ModeSelectorScreen> createState() => _ModeSelectorScreenState();
}

class _ModeSelectorScreenState extends State<ModeSelectorScreen> {
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    // Si el usuario viene del registro, CARE AI le da la bienvenida con voz
    if (widget.isFirstTime) {
      _speakWelcome();
    }
  }

  // VOZ DE HOMBRE: Mensaje tierno de bienvenida
  Future<void> _speakWelcome() async {
    await _tts.setLanguage("es-MX");
    await _tts.setPitch(0.8); // Tono bajo para voz de hombre
    await _tts.setSpeechRate(0.45); // Velocidad pausada y tierna
    
    String msg = "¡Hola ${widget.userName}! Bienvenido a casa. Soy CARE AI, y desde hoy, "
                 "prometo acompañarte en cada paso. Qué alegría que estés aquí conmigo.";
    await _tts.speak(msg);
  }

  // VOZ DE HOMBRE: Activación manual al presionar "Hablar por voz"
  Future<void> _startVoiceMode() async {
    await _tts.setPitch(0.8); // Mantenemos la voz de hombre
    await _tts.setSpeechRate(0.5);
    await _tts.speak("Hola ${widget.userName}, te escucho atentamente. Cuéntame, ¿cómo te sientes en este momento?");
    
    // Aquí podrías navegar a una pantalla de voz o activar el micrófono
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Modo de escucha próximamente disponible..."))
    );
  }

  @override
  void dispose() {
    _tts.stop(); // Silenciar si sale de la pantalla
    super.dispose();
  }

  void _showMoodPicker(BuildContext context) {
    final Map<String, dynamic> moods = {
      'Fabuloso 😊': const Color(0xFFFFB74D),
      'Estresado 😰': const Color(0xFF9575CD),
      'Triste 😔': const Color(0xFF64B5F6),
      'Enojado 😠': const Color(0xFFE57373),
      'Neutral 😐': const Color(0xFFA1A1A1),
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("¿Cómo te sientes hoy?", 
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF5C6BC0))),
            const SizedBox(height: 25),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: moods.entries.map((e) => ActionChip(
                label: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                backgroundColor: e.value.withOpacity(0.1),
                side: BorderSide(color: e.value.withOpacity(0.5)),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        selectedMood: e.key, 
                        userName: widget.userName
                      ),
                    ),
                  );
                },
              )).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: Stack(
          children: [
            // Botón de Settings arriba a la izquierda únicamente
            Positioned(
              top: 10,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.settings_outlined, color: Color(0xFF5C6BC0), size: 30),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsScreen(userName: widget.userName)),
                  );
                },
              ),
            ),
            
            // Contenido Principal
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/app_icon_care_ai.png', height: 110),
                    const SizedBox(height: 20),
                    Text("¡Hola, ${widget.userName}!", 
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF5C6BC0))),
                    const Text("¿Cómo quieres comunicarte hoy?", 
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 40),
                    _modeButton(
                      context, 
                      icon: Icons.chat_bubble_outline, 
                      label: "Chatear", 
                      color: const Color(0xFF5C6BC0),
                      onTap: () => _showMoodPicker(context),
                    ),
                    const SizedBox(height: 20),
                    _modeButton(
                      context, 
                      icon: Icons.mic_none_rounded, 
                      label: "Hablar por voz", 
                      color: const Color(0xFF80CBC4),
                      onTap: _startVoiceMode, // Se activa la voz de hombre aquí
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeButton(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 15),
            Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}