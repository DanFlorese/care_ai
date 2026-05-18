/// Define quién envía el mensaje en el chat
enum MessageRole { ai, user }

/// Modelo para los mensajes de la conversación en tiempo real
class ChatMessage {
  final String text;
  final MessageRole role;
  final bool isExercise;

  ChatMessage({
    required this.text, 
    required this.role, 
    this.isExercise = false,
  });
}

/// Modelo para el expediente semanal (Historial guardado en Supabase)
class MoodRecord {
  final String id;
  final String mood;
  final DateTime date;

  MoodRecord({
    required this.id,
    required this.mood, 
    required this.date,
  });

  /// Mapeo de datos: Convierte el JSON que viene de Supabase a un objeto de Flutter
  factory MoodRecord.fromMap(Map<String, dynamic> map) {
    return MoodRecord(
      id: map['id'] ?? '',
      mood: map['mood_text'] ?? 'Sin registro',
      // Convertimos el String de la base de datos a un objeto DateTime real
      date: DateTime.parse(map['created_at']),
    );
  }

  /// Opcional: Para enviar datos a Supabase de forma ordenada
  Map<String, dynamic> toMap(String userId) {
    return {
      'user_id': userId,
      'mood_text': mood,
      'created_at': date.toIso8601String(),
    };
  }
}