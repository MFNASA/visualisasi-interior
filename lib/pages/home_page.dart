import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/auth_provider.dart';
import 'history_page.dart';

// ⭐ ADD
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? selectedImage;
  final ImagePicker picker = ImagePicker();

  final TextEditingController panjangController = TextEditingController();
  final TextEditingController tinggiController = TextEditingController();
  final TextEditingController lembarController = TextEditingController();
  String? selectedRoom;

  // ⭐ ADD — Buat instance API Service
  final ApiService api = ApiService();

  @override
  void initState() {
    super.initState();
    requestCameraPermission();
  }

  /// ⭐ ADD — Fungsi kirim data ke API Flask
  Future<void> submitToApi() async {
    if (selectedImage == null) return;

    final panjang = panjangController.text;
    final tinggi = tinggiController.text;
    final lembar = lembarController.text;
    final ruangan = selectedRoom ?? "Tidak dipilih";

    try {
      final result = await api.sendFormData(
        imageFile: selectedImage!,
        panjang: panjang,
        tinggi: tinggi,
        lembar: lembar,
        ruangan: ruangan,
      );

      debugPrint("API Response: $result");
    } catch (e) {
      debugPrint("API ERROR: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal mengirim data: $e")),
      );
    }
  }

  /// ========================== IZIN ==========================
  Future<void> requestCameraPermission() async {
    final cameraStatus = await Permission.camera.status;
    if (!cameraStatus.isGranted) {
      await Permission.camera.request();
    }
    final storageStatus = await Permission.photos.status;
    if (!storageStatus.isGranted) {
      await Permission.photos.request();
    }
  }

  /// ========================== PILIH GAMBAR ==========================
  Future<void> pickImage(bool fromCamera) async {
    try {
      if (fromCamera) {
        final status = await Permission.camera.request();
        if (status.isDenied || status.isPermanentlyDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Izin kamera diperlukan untuk mengambil foto"),
            ),
          );
          await openAppSettings();
          return;
        }
      }

      final XFile? image = await picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 90,
      );

      if (image != null) {
        setState(() => selectedImage = File(image.path));
      } else {
        debugPrint("❗ Tidak ada gambar yang dipilih.");
      }
    } catch (e) {
      debugPrint("❌ Error saat membuka kamera/galeri: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal membuka kamera: $e")));
    }
  }

  void _showMenu(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.history, color: Colors.white70),
              title: const Text(
                'Riwayat',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.white70),
              title: const Text(
                'Pengaturan Akun',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("🔧 Halaman pengaturan belum tersedia."),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () {
                Navigator.pop(context);
                auth.logout();
              },
            ),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Beranda", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showMenu(context, auth),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // =============================================
            // IMAGE BOX
            // =============================================
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: selectedImage == null
                  ? const Center(
                      child: Text(
                        "Belum ada gambar.\nSilakan pilih atau ambil foto.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(selectedImage!, fit: BoxFit.cover),
                    ),
            ),

            const SizedBox(height: 25),

            // BUTTON CAMERA & GALLERY
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => pickImage(false),
                    icon: const Icon(Icons.photo),
                    label: const Text("Galeri"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => pickImage(true),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Kamera"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // FORM INPUT
            TextField(
              controller: panjangController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Panjang (meter)",
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                labelStyle: const TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: tinggiController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Tinggi (meter)",
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                labelStyle: const TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: lembarController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Lembar",
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                labelStyle: const TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              value: selectedRoom,
              dropdownColor: const Color(0xFF1A1A1A),
              decoration: InputDecoration(
                labelText: "Pilih Ruangan",
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                labelStyle: const TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(value: 'Kamar Tidur', child: Text('Kamar Tidur')),
                DropdownMenuItem(value: 'Ruang Santai', child: Text('Ruang Santai')),
                DropdownMenuItem(value: 'Ruang Makan', child: Text('Ruang Makan')),
                DropdownMenuItem(value: 'Kamar Mandi', child: Text('Kamar Mandi')),
              ],
              onChanged: (value) => setState(() => selectedRoom = value),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: selectedImage == null
                  ? null
                  : () async {

                      // ⭐ ADD — Panggil API
                      await submitToApi();

                      // SnackBar
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("✅ Gambar dan data berhasil disubmit."),
                          backgroundColor: Colors.green,
                        ),
                      );

                      // Pindah ke History
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoryPage(),
                        ),
                      );
                    },
              child: const Text("Submit"),
            ),
          ],
        ),
      ),
    );
  }
}