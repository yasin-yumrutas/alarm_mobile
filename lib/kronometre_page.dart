import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class KronometrePage extends StatefulWidget {
  const KronometrePage({super.key});

  @override
  State<KronometrePage> createState() => _KronometrePageState();
}

class _KronometrePageState extends State<KronometrePage> {
  late Timer _timer;
  int _seconds = 0;
  bool _isRunning = false;
  DateTime? _startTime;

  final SupabaseClient supabase = Supabase.instance.client;

  void _startPauseTimer() {
    if (_isRunning) {
      _timer.cancel();
      _logToSupabase(); // Bitince logla
    } else {
      _startTime = DateTime.now();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _seconds++);
      });
    }
    setState(() => _isRunning = !_isRunning);
  }

  Future<void> _logToSupabase() async {
    if (_startTime == null) return;

    final now = DateTime.now();
    final log = {
      'started_at': _startTime!.toUtc().toIso8601String(),
      'stopped_at': now.toUtc().toIso8601String(),
      'total_seconds': _seconds,
    };

    await supabase.from('stopwatch_logs').insert(log);
    _startTime = null;
  }

  void _resetTimer() {
    if (_isRunning) _timer.cancel();
    setState(() {
      _seconds = 0;
      _isRunning = false;
      _startTime = null;
    });
  }

  String _formatTime(int seconds) {
    final hours = (seconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$secs';
  }

  @override
  void dispose() {
    if (_isRunning) _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kronometre")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _formatTime(_seconds),
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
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
                  child: Text(_isRunning ? "Duraklat & Kaydet" : "Başlat"),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _resetTimer,
                  child: const Text("Sıfırla"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
