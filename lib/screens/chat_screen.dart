import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';
import '../widgets/chat_bubble.dart';
import 'history_screen.dart';

class ChatScreen extends StatefulWidget {
  final String selectedMood;
  final String userName;

  const ChatScreen({super.key, required this.selectedMood, required this.userName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  int _currentStep = 1;

  // Lista dinámica de sugerencias para el usuario
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _setupInitialGreeting();
    _saveMoodEntryToSupabase();
  }

  // --- IA PERSONALIZADA SEGÚN EL MOOD ---
  void _setupInitialGreeting() {
    String greeting = "";
    
    // Maquillaje de respuestas según el estado de ánimo
    if (widget.selectedMood.contains('Fabuloso')) {
      greeting = "¡Qué energía, ${widget.userName}! Me encanta verte así. Cuéntame, ¿qué es lo mejor que te ha pasado hoy?";
      _suggestions = ["¡Todo va genial!", "He logrado algo importante", "Solo me siento con mucha paz"];
    } else if (widget.selectedMood.contains('Estresado')) {
      greeting = "Hola ${widget.userName}. Noto que traes mucho peso hoy. Estoy aquí contigo, ¿quieres soltar un poco de esa carga?";
      _suggestions = ["La verdad... un poco estresado", "Tengo mucho trabajo", "Necesito un respiro"];
    } else if (widget.selectedMood.contains('Triste')) {
      greeting = "Lo siento mucho, ${widget.userName}. Se vale no estar bien. Aquí tienes un espacio seguro, ¿qué tienes en mente?";
      _suggestions = ["Me siento solo", "Ha sido un día difícil", "No lo sé... solo estoy triste"];
    } else if (widget.selectedMood.contains('Enojado')) {
      greeting = "Te escucho, ${widget.userName}. A veces el mundo es frustrante. ¿Qué es lo que más te está molestando ahora?";
      _suggestions = ["Estoy furioso con alguien", "Nada sale como quiero", "Solo necesito explotar"];
    } else {
      greeting = "Hola ${widget.userName}, estoy aquí contigo. ¿Cómo te sientes en este momento?";
      _suggestions = ["Estoy bien", "Todo normal", "Un poco cansado"];
    }

    _addBotMessage(greeting);
  }

  // --- SIMULACIÓN DE FLUJO PREMIUM ---
  void _simulateAIResponse(String userText) async {
    setState(() { 
      _isTyping = true;
      _suggestions = []; // Limpiamos sugerencias mientras "piensa"
    });
    _scrollToBottom();

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    switch (_currentStep) {
      case 1:
        _addBotMessage("Gracias por abrirte conmigo, ${widget.userName}. Podemos tomarnos un momento juntos para procesar esto si quieres.");
        _suggestions = ["Sí... me ayudaría", "No estoy seguro", "¿Qué sugieres?"];
        _currentStep++;
        break;
      case 2:
        _addBotMessage("Bien, hagamos algo sencillo pero poderoso. Respira conmigo paso a paso.");
        await _runBreathingExercise();
        _addBotMessage("¿Cómo te sientes después de esto? ¿Quieres seguir un poco más?");
        _suggestions = ["Mejor, sigamos", "Prefiero parar aquí", "Ok... lo intento"];
        _currentStep++;
        break;
      case 3:
        _addBotMessage("A veces solo necesitamos una pequeña pausa. ¿Te gustaría intentar relajar un poco tu mente o prefieres que solo te escuche?");
        _suggestions = ["Relajarme, lo necesito", "Solo escúchame", "Cuéntame un consejo"];
        _currentStep++;
        break;
      default:
        _addBotMessage("Me hace muy feliz acompañarte, ${widget.userName}. Recuerda que eres más fuerte de lo que crees. ¿Hay algo más en lo que pueda apoyarte?");
        _suggestions = ["Gracias CARE AI", "Hablamos luego", "Mañana te cuento más"];
    }

    setState(() => _isTyping = false);
    _scrollToBottom();
  }

  // --- EJERCICIO DE RESPIRACIÓN (MANTENIDO) ---
  Future<void> _runBreathingExercise() async {
    List<Map<String, dynamic>> exercise = [
      {"text": "Inhala profundamente...", "time": 3},
      {"text": "Sostén el aire...", "time": 2},
      {"text": "Exhala lentamente...", "time": 4},
      {"text": "Una vez más, por ti...", "time": 1},
      {"text": "Inhala...", "time": 3},
      {"text": "Sostén...", "time": 2},
      {"text": "Exhala...", "time": 4},
    ];
    for (var step in exercise) {
      await Future.delayed(Duration(seconds: step['time']!));
      _addBotMessage(step['text']!);
      _scrollToBottom();
    }
  }

  void _addBotMessage(String text) {
    setState(() { _messages.add(ChatMessage(role: MessageRole.ai, text: text)); });
  }

  void _handleSend([String? text]) {
    final userText = text ?? _controller.text;
    if (userText.trim().isEmpty) return;
    _controller.clear();
    setState(() { _messages.add(ChatMessage(role: MessageRole.user, text: userText)); });
    _simulateAIResponse(userText);
    _scrollToBottom();
  }

  // --- UI MAQUILLADA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: _messages.length,
                itemBuilder: (context, index) => ChatBubble(message: _messages[index]),
              ),
            ),
            if (_isTyping) const Padding(padding: EdgeInsets.all(8.0), child: LinearProgressIndicator(color: Color(0xFF5C6BC0))),
            
            // FILA DE SUGERENCIAS (PREMIUM LOOK)
            if (_suggestions.isNotEmpty && !_isTyping) _buildSuggestionsRow(),
            
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsRow() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _suggestions.map((s) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: ActionChip(
            label: Text(s, style: const TextStyle(fontSize: 12, color: Color(0xFF5C6BC0))),
            backgroundColor: Colors.white,
            shape: StadiumBorder(side: BorderSide(color: const Color(0xFF5C6BC0).withOpacity(0.2))),
            onPressed: () => _handleSend(s),
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 25, backgroundColor: const Color(0xFFF5F7FF), child: Image.asset('assets/images/app_icon_care_ai.png')),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CARE AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5C6BC0))),
                Text('Sintiéndote: ${widget.selectedMood}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.history, color: Color(0xFF5C6BC0)), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()))),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFEEEEEE)))),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Escribe un mensaje...",
                filled: true, fillColor: const Color(0xFFF7F8FA),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onSubmitted: (_) => _handleSend(),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            backgroundColor: const Color(0xFF5C6BC0),
            child: IconButton(icon: const Icon(Icons.send, color: Colors.white, size: 20), onPressed: () => _handleSend()),
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _saveMoodEntryToSupabase() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client.from('mood_records').insert({
          'user_id': user.id,
          'mood_label': widget.selectedMood,
          'mood_text': 'Sesión de chat iniciada por ${widget.userName}',
        });
      }
    } catch (e) {
      debugPrint('Error Supabase: $e');
    }
  }
}