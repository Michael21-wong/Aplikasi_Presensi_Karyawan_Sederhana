class Karyawan {
  final int id;
  final String nama;
  final String jabatan;

  Karyawan({
    required this.id,
    required this.nama,
    required this.jabatan,
  });

  factory Karyawan.fromJson(Map<String, dynamic> json) {
    return Karyawan(
      id: int.parse(json['id'].toString()),
      nama: json['nama'] ?? '',
      jabatan: json['jabatan'] ?? '',
    );
  }
}
