import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class IlacPage extends StatefulWidget {
  const IlacPage({super.key});

  @override
  State<IlacPage> createState() => _IlacPageState();
}

class _IlacPageState extends State<IlacPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController _ilacController = TextEditingController();
  TimeOfDay? _selectedTime;
  List<Map<String, dynamic>> _ilaclar = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadIlaclar();
  }

  Future<void> _loadIlaclar() async {
    setState(() => isLoading = true);
    final response = await supabase
        .from('medications')
        .select()
        .order('time', ascending: true);
    setState(() {
      _ilaclar = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> _saatSec() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _ilacEkle() async {
    if (_ilacController.text.isEmpty || _selectedTime == null) return;

    final timeStr =
        '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}:00';

    await supabase.from('medications').insert({
      'name': _ilacController.text.trim(),
      'time': timeStr,
      'active': true,
    });

    _ilacController.clear();
    _selectedTime = null;
    await _loadIlaclar();
  }

  Future<void> _toggleIlac(String id, bool newStatus) async {
    await supabase.from('medications').update({'active': newStatus}).eq('id', id);
    await _loadIlaclar();
  }

  Future<void> _silIlac(String id) async {
    await supabase.from('medications').delete().eq('id', id);
    await _loadIlaclar();
  }

  @override
  void dispose() {
    _ilacController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("İlaç Hatırlatıcı")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _ilacController,
              decoration: const InputDecoration(
                labelText: "İlaç Adı",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _saatSec,
                  child: const Text("Saat Seç"),
                ),
                const SizedBox(width: 12),
                Text(
                  _selectedTime != null
                      ? _selectedTime!.format(context)
                      : "Saat seçilmedi",
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _ilacEkle,
              child: const Text("İlaç Ekle"),
            ),
            const SizedBox(height: 20),
            const Divider(),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _ilaclar.length,
                      itemBuilder: (context, index) {
                        final ilac = _ilaclar[index];
                        final id = ilac['id'].toString();
                        final saat = (ilac['time'] as String).substring(0, 5);
                        final ad = ilac['name'];
                        final aktif = ilac['active'] as bool;

                        return Dismissible(
                          key: Key(id),
                          background: Container(color: Colors.red),
                          onDismissed: (_) => _silIlac(id),
                          child: ListTile(
                            title: Text("$ad - $saat"),
                            trailing: Switch(
                              value: aktif,
                              onChanged: (val) => _toggleIlac(id, val),
                            ),
                          ),
                        );
                      },
                    ),
            )
          ],
        ),
      ),
    );
  }
}
