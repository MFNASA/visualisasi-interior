import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/history_provider.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final historyProvider = Provider.of<HistoryProvider>(context);
    final historyList = historyProvider.history;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Gambar"),
      ),
      body: historyList.isEmpty
          ? const Center(
              child: Text(
                "Belum ada riwayat.",
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: historyList.length,
              itemBuilder: (context, index) {
                final imagePath = historyList[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 15),
                  elevation: 3,
                  child: ListTile(
                    leading: Image.file(
                      File(imagePath),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                    title: Text("Gambar ke-${index + 1}"),
                    subtitle: Text(imagePath),

                    // Menampilkan gambar penuh
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailImagePage(imagePath: imagePath),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class DetailImagePage extends StatelessWidget {
  final String imagePath;

  const DetailImagePage({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Gambar"),
      ),
      body: Center(
        child: Image.file(File(imagePath)),
      ),
    );
  }
}
