import 'package:flutter/material.dart';
import 'screens/payoff_page.dart';
import 'screens/listeler_page.dart'; // Çeki listesi ilk sayfası
import 'screens/liste_detay_page.dart'; // Detay sayfası (içeri aktarım için gerekli olabilir)

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "GC Barkod Uygulaması",
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: const PayOffPage(), // Başlangıç sayfası
    );
  }
}
