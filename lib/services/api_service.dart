import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  final String baseUrl = "http://10.0.2.2:5000";

  Future<Map<String, dynamic>> sendFormData({
    required File imageFile,
    required String panjang,
    required String tinggi,
    required String lembar,
    required String ruangan,
  }) async {
    final uri = Uri.parse("$baseUrl/api/upload");
    final request = http.MultipartRequest("POST", uri);

    request.fields["panjang"] = panjang;
    request.fields["tinggi"] = tinggi;
    request.fields["lembar"] = lembar;
    request.fields["ruangan"] = ruangan;

    request.files.add(
      await http.MultipartFile.fromPath("image", imageFile.path),
    );

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(body);
    } else {
      throw Exception("Upload gagal: $body");
    }
  }
}
