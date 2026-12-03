import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/karyawan.dart';
import '../models/presensi.dart';

class ApiService {

  // Alamat backend
  static const String baseUrl =
      'http://localhost:3000/api/presensi';

  // 1. Mengambil daftar karyawan
  static Future<List<Karyawan>> getKaryawan() async {
    final response = await http.get(
      Uri.parse('$baseUrl/karyawan'),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data
          .map((item) => Karyawan.fromJson(item))
          .toList();
    } else {
      throw Exception('Gagal mengambil data karyawan');
    }
  }

  // 2. Mengambil data presensi
  static Future<List<Presensi>> getPresensi() async {
    final response = await http.get(
      Uri.parse(baseUrl),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data
          .map((item) => Presensi.fromJson(item))
          .toList();
    } else {
      throw Exception('Gagal mengambil data presensi');
    }
  }

  // 3. Melakukan presensi masuk
  static Future<void> presensiMasuk(int karyawanId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/masuk'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'karyawan_id': karyawanId,
      }),
    );

    if (response.statusCode != 201) {
      final data = jsonDecode(response.body);

      throw Exception(
        data['message'] ?? 'Gagal melakukan presensi masuk',
      );
    }
  }

  // 4. Melakukan presensi pulang
  static Future<void> presensiPulang(int id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/pulang/$id'),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);

      throw Exception(
        data['message'] ?? 'Gagal melakukan presensi pulang',
      );
    }
  }
}
