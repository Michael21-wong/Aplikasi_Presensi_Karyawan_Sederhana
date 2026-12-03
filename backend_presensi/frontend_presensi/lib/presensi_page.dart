import 'package:flutter/material.dart';

import 'models/karyawan.dart';
import 'models/presensi.dart';
import 'services/api_service.dart';

class PresensiPage extends StatefulWidget {
  const PresensiPage({super.key});

  @override
  State<PresensiPage> createState() => _PresensiPageState();
}

class _PresensiPageState extends State<PresensiPage> {
  List<Karyawan> daftarKaryawan = [];
  List<Presensi> daftarPresensi = [];

  int? karyawanTerpilih;

  bool sedangMemuat = true;
  String pesanError = '';

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  // Mengambil data karyawan dan presensi
  Future<void> ambilData() async {
    setState(() {
      sedangMemuat = true;
      pesanError = '';
    });

    try {
      final karyawan = await ApiService.getKaryawan();
      final presensi = await ApiService.getPresensi();

      if (!mounted) return;

      setState(() {
        daftarKaryawan = karyawan;
        daftarPresensi = presensi;
        sedangMemuat = false;

        if (karyawanTerpilih != null &&
            !karyawan.any((item) => item.id == karyawanTerpilih)) {
          karyawanTerpilih = null;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        pesanError = e.toString();
        sedangMemuat = false;
      });
    }
  }

  // Mencari data presensi hari ini untuk karyawan terpilih
  Presensi? presensiHariIni(int karyawanId) {
    final hariIni = DateTime.now().toIso8601String().split('T')[0];

    for (final item in daftarPresensi) {
      if (item.karyawanId == karyawanId &&
          item.tanggal.startsWith(hariIni)) {
        return item;
      }
    }

    return null;
  }

  // Melakukan presensi masuk
  Future<void> lakukanPresensiMasuk() async {
    if (karyawanTerpilih == null) return;

    try {
      await ApiService.presensiMasuk(karyawanTerpilih!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Presensi masuk berhasil'),
        ),
      );

      await ambilData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // Melakukan presensi pulang
  Future<void> lakukanPresensiPulang(int id) async {
    try {
      await ApiService.presensiPulang(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Presensi pulang berhasil'),
        ),
      );

      await ambilData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Presensi Karyawan'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: ambilData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: sedangMemuat
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : pesanError.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(pesanError),
                      TextButton(
                        onPressed: ambilData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: ambilData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [

                      const Text(
                        'Pilih Karyawan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<int>(
                        value: karyawanTerpilih,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Pilih nama karyawan',
                        ),
                        items: daftarKaryawan.map((karyawan) {
                          return DropdownMenuItem<int>(
                            value: karyawan.id,
                            child: Text(
                              '${karyawan.nama} - ${karyawan.jabatan}',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            karyawanTerpilih = value;
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      if (karyawanTerpilih != null)
                        tampilkanStatusKaryawan(),

                      const SizedBox(height: 25),

                      const Text(
                        'Riwayat Presensi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (daftarPresensi.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text('Belum ada data presensi'),
                          ),
                        )
                      else
                        ...daftarPresensi.map((item) {
                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.person,
                                color: Colors.blue,
                              ),
                              title: Text(item.nama),
                              subtitle: Text(
                                'Jabatan: ${item.jabatan}\n'
                                'Tanggal: ${item.tanggal}\n'
                                'Masuk: ${item.jamMasuk}\n'
                                'Pulang: ${item.jamPulang ?? "Belum presensi pulang"}',
                              ),
                              isThreeLine: true,
                            ),
                          );
                        }),
                    ],
                  ),
                ),
    );
  }

  // Tampilan status dan tombol presensi
  Widget tampilkanStatusKaryawan() {
    final data = presensiHariIni(karyawanTerpilih!);

    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Status Presensi Hari Ini',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            if (data == null) ...[
              const Text('Belum melakukan presensi masuk'),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: lakukanPresensiMasuk,
                  icon: const Icon(Icons.login),
                  label: const Text('Presensi Masuk'),
                ),
              ),
            ] else if (data.jamPulang == null) ...[
              Text('Jam masuk: ${data.jamMasuk}'),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    lakukanPresensiPulang(data.id);
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Presensi Pulang'),
                ),
              ),
            ] else ...[
              Text('Jam masuk: ${data.jamMasuk}'),
              Text('Jam pulang: ${data.jamPulang}'),
              const SizedBox(height: 10),
              const Text(
                'Presensi hari ini telah lengkap.',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}