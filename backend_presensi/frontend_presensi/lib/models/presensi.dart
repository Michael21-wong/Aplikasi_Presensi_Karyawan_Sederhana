class Presensi {
  final int id;
  final int karyawanId;
  final String nama;
  final String jabatan;
  final String tanggal;
  final String jamMasuk;
  final String? jamPulang;

  Presensi({
    required this.id,
    required this.karyawanId,
    required this.nama,
    required this.jabatan,
    required this.tanggal,
    required this.jamMasuk,
    this.jamPulang,
  });

  factory Presensi.fromJson(Map<String, dynamic> json) {
    return Presensi(
      id: int.parse(json['id'].toString()),
      karyawanId: int.parse(json['karyawan_id'].toString()),
      nama: json['nama'] ?? '',
      jabatan: json['jabatan'] ?? '',
      tanggal: json['tanggal'].toString().split('T')[0],
      jamMasuk: json['jam_masuk'].toString(),
      jamPulang: json['jam_pulang']?.toString(),
    );
  }
}
