# SPK Pemilihan Supplier (AHP Method)

Sistem Pendukung Keputusan (SPK) untuk pemilihan supplier menggunakan metode **Analytical Hierarchy Process (AHP)**. Proyek ini terdiri dari backend berbasis PHP (API) dan frontend aplikasi mobile berbasis Flutter.

## 🚀 Fitur Utama

- **Manajemen Supplier**: Tambah, edit, dan hapus data supplier.
- **Konfigurasi Kriteria**: Pengaturan kriteria penilaian (Harga, Kualitas, Ketepatan Pengiriman, Pelayanan).
- **Perhitungan AHP**: Perbandingan berpasangan antar kriteria dan supplier untuk menentukan bobot dan peringkat.
- **Visualisasi Hasil**: Menampilkan hasil perhitungan dalam bentuk peringkat dan grafik.
- **Riwayat Evaluasi**: Menyimpan dan melihat kembali hasil evaluasi sebelumnya.

## 🛠️ Tools & Teknologi

- **Backend**:
  - PHP (PDO)
  - MySQL Database
  - XAMPP (Apache & MySQL)
- **Frontend**:
  - Flutter SDK
  - Dart
  - fl_chart (untuk visualisasi)
  - Google Fonts

## 📋 Prasyarat

Sebelum memulai, pastikan Anda telah menginstal:

- [XAMPP](https://www.apachefriends.org/)
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Android Studio](https://developer.android.com/studio) atau [VS Code](https://code.visualstudio.com/) dengan ekstensi Flutter & Dart.

---

## ⚙️ Cara Setup Proyek

### 1. Setup Backend (Database & API)

1. Buka **XAMPP Control Panel**.
2. Aktifkan modul **Apache** dan **MySQL**.
   - *Catatan: Pastikan Apache berjalan di port 8080 (sesuai konfigurasi API).*
3. Buka [localhost:8080/phpmyadmin/](http://localhost:8080/phpmyadmin/).
4. Buat database baru dengan nama `db_spk_supplier`.
5. Import file `db_spk_supplier.sql` yang ada di root direktori proyek ini ke dalam database tersebut.
6. Cek file `api/config.php` dan sesuaikan kredensial database jika diperlukan:

   ```php
   $host = "localhost";
   $db_name = "db_spk_supplier";
   $username = "root";
   $password = "";
   ```

### 2. Setup Aplikasi Mobile (Flutter)

1. Buka terminal atau command prompt.
2. Masuk ke direktori `mobile/`:

   ```bash
   cd mobile
   ```

3. Jalankan perintah untuk mengambil dependensi:

   ```bash
   flutter pub get
   ```

4. Cek konfigurasi Endpoint API di `lib/services/api_service.dart`. Pastikan `baseUrl` mengarah ke alamat IP server/localhost Anda:

   ```dart
   static String get baseUrl => 'http://localhost:8080/SPK-Pemilihan-supplier/api';
   ```

   - *Tip: Jika menjalankan di Emulator Android, gunakan `http://10.0.2.2:8080/...`.*

5. Jalankan aplikasi:

   ```bash
   flutter run
   ```

---

## 📊 Metodologi AHP

Proyek ini mengimplementasikan metode AHP dengan langkah-langkah:

1. **Dekomposisi**: Memecah masalah menjadi hierarki (Goal -> Kriteria -> Alternatif/Supplier).
2. **Perbandingan Berpasangan**: Memberikan nilai bobot antar elemen menggunakan skala Satty (1-9).
3. **Sintesis Prioritas**: Menghitung Eigenvector untuk mendapatkan bobot akhir.
4. **Cek Konsistensi**: Memastikan nilai Consistency Ratio (CR) < 0.1 agar hasil valid.

---

## 📂 Struktur Direktori

- `api/`: Berisi file backend PHP (API).
- `mobile/`: Source code aplikasi Flutter.
- `db_spk_supplier.sql`: Schema database MySQL.
- `asset/`: Aset gambar dan media lainnya.
