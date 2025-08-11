import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class LocationSaatPage extends StatefulWidget {
  const LocationSaatPage({super.key});

  @override
  State<LocationSaatPage> createState() => _LocationSaatPageState();
}

class _LocationSaatPageState extends State<LocationSaatPage> {
  String selectedCity = 'Europe/Istanbul';
  String time = '';
  bool isLoading = false;

  final List<String> cities = [
    'Europe/Istanbul',
    'America/New_York',
    'Asia/Tokyo',
    'Europe/London',
    'Asia/Dubai',
  ];

  Future<void> fetchTime(String timezone) async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://worldtimeapi.org/api/timezone/$timezone'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          time = data['datetime'].substring(11, 19); // HH:MM:SS
        });
      } else {
        setState(() {
          time = 'Veri alınamadı';
        });
      }
    } catch (e) {
      setState(() {
        time = 'Hata: $e';
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchTime(selectedCity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Dünya Saatleri")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            DropdownButton<String>(
              value: selectedCity,
              isExpanded: true,
              onChanged: (value) {
                if (value != null) {
                  setState(() => selectedCity = value);
                  fetchTime(value);
                }
              },
              items: cities.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(city.replaceAll("_", " ")),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            isLoading
                ? const CircularProgressIndicator()
                : Text(
                    'Saat: $time',
                    style: const TextStyle(fontSize: 32),
                  ),
          ],
        ),
      ),
    );
  }
}
