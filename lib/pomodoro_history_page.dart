import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class PomodoroHistoryPage extends StatefulWidget {
  const PomodoroHistoryPage({super.key});

  @override
  State<PomodoroHistoryPage> createState() => _PomodoroHistoryPageState();
}

class _PomodoroHistoryPageState extends State<PomodoroHistoryPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final response = await supabase
        .from('pomodoro_logs')
        .select()
        .order('start_time', ascending: false)
        .limit(50);

    setState(() {
      _logs = List<Map<String, dynamic>>.from(response);
      _isLoading = false;
    });
  }

  String formatTime(DateTime time) =>
      DateFormat('dd MMM yyyy • HH:mm').format(time.toLocal());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pomodoro Geçmişi")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
              ? const Center(child: Text("Henüz kayıt yok."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    final log = _logs[index];
                    final start = DateTime.parse(log['start_time']);
                    final end = DateTime.parse(log['end_time']);
                    final duration = log['total_seconds'] ?? 0;

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.timer),
                        title: Text("${(duration ~/ 60)} dakika"),
                        subtitle: Text("${formatTime(start)} → ${formatTime(end)}"),
                      ),
                    );
                  },
                ),
    );
  }
}
