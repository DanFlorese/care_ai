import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  // Función opcional para disparar el resumen con IA
  void _generateAISummary(BuildContext context, List<Map<String, dynamic>> records) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFF5C6BC0), size: 40),
            const SizedBox(height: 15),
            const Text(
              "Análisis de CARE AI",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF5C6BC0)),
            ),
            const SizedBox(height: 10),
            Text(
              "Has tenido ${records.length} momentos registrados esta semana. Mantienes una actitud positiva, sigue respirando profundo.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5C6BC0), foregroundColor: Colors.white),
              child: const Text("ENTENDIDO"),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        title: const Text(
          "Expediente Semanal", 
          style: TextStyle(color: Color(0xFF5C6BC0), fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF5C6BC0)),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        // Escuchamos solo los registros del usuario actual
        stream: Supabase.instance.client
            .from('mood_records')
            .stream(primaryKey: ['id'])
            .eq('user_id', user?.id ?? '')
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF5C6BC0)));
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 15),
                  const Text("No hay registros en tu expediente aún.", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final records = snapshot.data!;

          return Column(
            children: [
              // Banner de resumen rápido
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF5C6BC0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Colors.white),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        "Tienes ${records.length} registros guardados.",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final item = records[index];
                    final date = DateTime.parse(item['created_at']);
                    
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFF0F2F5),
                          child: Icon(Icons.calendar_month, color: Color(0xFF5C6BC0), size: 20),
                        ),
                        title: Text(
                          item['mood_text'] ?? 'Sin texto',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          "${date.day}/${date.month}/${date.year}  •  ${date.hour}:${date.minute.toString().padLeft(2, '0')}",
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      // BOTÓN FLOTANTE PARA EL RESUMEN SEMANAL
      floatingActionButton: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Supabase.instance.client
            .from('mood_records')
            .stream(primaryKey: ['id'])
            .eq('user_id', user?.id ?? ''),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return FloatingActionButton.extended(
              onPressed: () => _generateAISummary(context, snapshot.data!),
              backgroundColor: const Color(0xFF80CBC4),
              icon: const Icon(Icons.analytics_outlined),
              label: const Text("VER RESUMEN IA"),
            );
          }
          return const SizedBox.shrink();
        }
      ),
    );
  }
}