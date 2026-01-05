import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat")),
      body: Center(
        child: Text(
          "Belum ada riwayat 📄",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}
