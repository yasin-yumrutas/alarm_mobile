import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AlarmPage extends StatefulWidget {
  const AlarmPage({super.key});

  @override
  State<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends State<AlarmPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> alarms = [];

  TimeOfDay? _selectedTime;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAlarms();
  }

  Future<void> _loadAlarms() async {
    setState(() => isLoading = true);
    final response = await supabase
        .from('alarms')
        .select()
        .order('time', ascending: true);
    setState(() {
      alarms = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> _addAlarm() async {
    if (_selectedTime == null) return;

    final timeStr =
        '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}:00';

    await supabase.from('alarms').insert({
      'time': timeStr,
      'active': true,
    });

    _selectedTime = null;
    await _loadAlarms();
  }

  Future<void> _deleteAlarm(String id) async {
    await supabase.from('alarms').delete().eq('id', id);
    await _loadAlarms();
  }

  Future<void> _toggleAlarm(String id, bool newStatus) async {
    await supabase.from('alarms').update({'active': newStatus}).eq('id', id);
    await _loadAlarms();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
      await _addAlarm();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Alarm Ayarları"),
        actions: [
          IconButton(
            onPressed: _pickTime,
            icon: const Icon(Icons.add_alarm),
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : alarms.isEmpty
              ? const Center(child: Text("Hiç alarm yok."))
              : ListView.builder(
                  itemCount: alarms.length,
                  itemBuilder: (context, index) {
                    final alarm = alarms[index];
                    final alarmId = alarm['id'].toString();
                    final time = (alarm['time'] as String).substring(0, 5);
                    final isActive = alarm['active'] as bool;

                    return ListTile(
                      leading: const Icon(Icons.alarm),
                      title: Text("Alarm: $time"),
                      trailing: Switch(
                        value: isActive,
                        onChanged: (val) => _toggleAlarm(alarmId, val),
                      ),
                      onLongPress: () => _deleteAlarm(alarmId),
                
                    );
                
                  },
                
                ),
                
    );
  }
}
