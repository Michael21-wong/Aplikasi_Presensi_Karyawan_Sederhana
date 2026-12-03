# Aplikasi Presensi Karyawan

## Menjalankan aplikasi

Pastikan MySQL aktif dan konfigurasi koneksi database sudah tersedia di file
`.env` pada folder proyek utama.

1. Dari folder utama proyek, jalankan backend:

   ```powershell
   npm install
   npm start
   ```

   Backend berjalan di `http://localhost:3000`.

2. Buka terminal kedua, lalu jalankan Flutter:

   ```powershell
   cd frontend_presensi
   flutter pub get
   flutter run -d chrome
   ```

Jalankan backend dan Flutter secara bersamaan. Jika backend belum aktif, aplikasi
tidak dapat mengambil data dari API `http://localhost:3000/api/presensi`.
