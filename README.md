# CatPedia

Aplikasi katalog ras kucing dan ulasan komunitas berbasis **Flutter** untuk Tugas II Pemrograman Mobile II (UTB), terintegrasi dengan **Supabase (PostgreSQL)** menggunakan **Riverpod** dan **Clean Architecture**.

## Identitas
- **Nama:** Falix Iqbal Wahyudi
- **NIM:** 24552011175
- **Kelas:** TIF RM 24B

## Fitur
- Katalog ras kucing (ambil data dari Supabase) dengan pencarian & filter perawatan/favorit
- Tandai favorit langsung tersimpan ke database
- Tambah & hapus data ras kucing
- Detail ras lengkap beserta baca, tulis, dan hapus ulasan komunitas
- Penanganan kondisi *loading* dan *error* dengan tombol coba lagi

## Teknologi & Struktur
- **Framework:** Flutter (Dart)
- **Backend:** Supabase (`supabase_flutter`)
- **State Management:** Flutter Riverpod (`flutter_riverpod`)
- **Arsitektur:** Clean Architecture (`core`, `domain`, `data`, `presentation`)

## Cara Menjalankan
1. Jalankan `supabase_schema.sql` di SQL Editor Supabase.
2. Sesuaikan URL dan Publishable Key di `lib/core/config/supabase_config.dart`.
3. Jalankan:
   ```bash
   flutter pub get
   flutter run
   ```
