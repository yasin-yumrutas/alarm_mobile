import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:intl/intl.dart';
import 'pomodoro_history_page.dart'; // ⬅️ Sayfa yönlendirmesi için gerekli

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> {
  static const int workDuration = 25 * 60; // 25 dakika
  static const int breakDuration = 5 * 60; // 5 dakika

  int _remainingSeconds = workDuration;
  bool _isRunning = false;
  bool _isWorkTime = true;
  Timer? _timer;
  DateTime? _sessionStart;

  final SupabaseClient supabase = Supabase.instance.client;

  void _startPauseTimer() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _sessionStart ??= DateTime.now();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _completeSession();
          }
        });
      });
    }
    setState(() => _isRunning = !_isRunning);
  }

  Future<void> _completeSession() async {
    _timer?.cancel();
    final endTime = DateTime.now();

    if (_sessionStart != null) {
      await supabase.from('pomodoro_logs').insert({
        'start_time': _sessionStart!.toUtc().toIso8601String(),
        'end_time': endTime.toUtc().toIso8601String(),
        'total_seconds': (_isWorkTime ? workDuration : breakDuration),
      });
    }

    // Otomatik mod geçişi
    setState(() {
      _isWorkTime = !_isWorkTime;
      _remainingSeconds = _isWorkTime ? workDuration : breakDuration;
      _isRunning = false;
      _sessionStart = null;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _isWorkTime ? workDuration : breakDuration;
      _sessionStart = null;
    });
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = _isWorkTime ? "Çalışma" : "Mola";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pomodoro Zamanlayıcı"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Geçmiş',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PomodoroHistoryPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              mode,
              style: TextStyle(
                fontSize: 24,
                color: _isWorkTime ? Colors.green : Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _formatTime(_remainingSeconds),
              style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _startPauseTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRunning ? Colors.red : Colors.green,
                  ),
                  child: Text(_isRunning ? "Duraklat" : "Başlat"),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: _resetTimer,
                  child: const Text("Sıfırla"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
