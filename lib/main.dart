import 'package:flutter/material.dart';
import 'notification_service.dart'; // Import service notifikasi kita
import 'login_page.dart';           // Pastikan kamu punya halaman login

void main() async {
  // Pastikan binding Flutter terinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi notifikasi agar siap digunakan
  await NotificationService.init();

  runApp(const StuntrackApp());
}

class StuntrackApp extends StatelessWidget {
  const StuntrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stuntrack',
      theme: ThemeData(
        primaryColor: const Color(0xFF0097B2),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0097B2),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0097B2),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          ),
        ),
      ),
      // Arahkan ke halaman login sebagai halaman pertama
      home: const LoginPage(),
    );
  }
}