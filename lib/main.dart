import 'package:flutter/material.dart';
import 'alarm_page.dart';
import 'location_saat_page.dart';
import 'kronometre_page.dart';
import 'ilac_page.dart';
import 'pomodoro_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://yjnfycyvqpnilrllupyw.supabase.co', // kendi URL'in
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlqbmZ5Y3l2cXBuaWxybGx1cHl3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTMzMDg3NjMsImV4cCI6MjA2ODg4NDc2M30.2uOePFgRvVHE0oWZ9Q_9WjgVDPuiDN1sfPwM8oqKTQU', // kendi public key'in
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alarm Uygulaması',
      theme: ThemeData.dark(),
      home: const RootPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _currentIndex = 0;
  final List<Widget> _pages = const [
    AlarmPage(),
    LocationSaatPage(),
    KronometrePage(),
    IlacPage(),
    PomodoroPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.alarm), label: 'Alarm'),
          BottomNavigationBarItem(icon: Icon(Icons.public), label: 'Saatler'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Kronometre'),
          BottomNavigationBarItem(icon: Icon(Icons.medical_services), label: 'İlaç'),
          BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'Pomodoro'),
        ],
    
      ),
    
    );
    
  }
}
