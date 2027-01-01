# CatPedia — Katalog Ras Kucing & Ulasan Komunitas

Aplikasi mobile berbasis **Flutter** untuk **Tugas II Pemrograman Mobile II** (Universitas Teknologi Bandung) yang terintegrasi langsung dengan remote server **Supabase (PostgreSQL)** menggunakan **Riverpod** dan struktur **Clean Architecture**.

## Identitas Mahasiswa
- **Nama:** Falix Iqbal Wahyudi
- **NIM:** 24552011175
- **Kelas:** TIF RM 24B

## Fitur Utama
1. **Katalog Ras Kucing (Fetch dari Supabase):** Menampilkan daftar ras kucing lengkap dengan foto, negara asal, tingkat perawatan, dan karakter sifat.
2. **Pencarian & Filter:** Cari ras berdasarkan nama/asal/sifat serta filter berdasarkan tingkat perawatan (`Mudah`, `Sedang`, `Intensif`) dan `Favorit`.
3. **Favorit Real-Time (Update ke Supabase):** Tandai/hapus favorit ras kucing yang langsung tersimpan di remote database.
4. **Tambah & Hapus Ras Kucing (Create & Delete ke Supabase):** Tambahkan data ras kucing baru langsung ke tabel `cat_breeds`.
5. **Ulasan & Tips Komunitas (Relasi Tabel `breed_reviews`):** Baca, kirim, dan hapus ulasan serta rating bintang (1–5) untuk setiap ras kucing.
6. **Penanganan Loading & Error:** Dilengkapi indikator pemuatan (*loading*) dan layar kesalahan (*error*) dengan tombol coba lagi (*retry*).

## Arsitektur & Teknologi
- **Framework:** Flutter (Dart)
- **Remote Server / Backend:** Supabase (`supabase_flutter`, PostgreSQL + REST API)
- **State Management:** Flutter Riverpod (`flutter_riverpod`)
- **Arsitektur:** Clean Architecture (`core`, `domain`, `data`, `presentation`)

```text
lib/
├── core/
│   ├── config/supabase_config.dart
│   ├── theme/app_theme.dart
│   └── widgets/state_views.dart
├── features/cat_pedia/
│   ├── domain/
│   │   ├── entities/ (cat_breed.dart, breed_review.dart)
│   │   └── repositories/cat_pedia_repository.dart
│   ├── data/
│   │   ├── models/ (cat_breed_model.dart, breed_review_model.dart)
│   │   ├── datasources/cat_pedia_remote_datasource.dart
│   │   └── repositories/cat_pedia_repository_impl.dart
│   └── presentation/
│       ├── providers/cat_pedia_providers.dart
│       ├── pages/ (home_page.dart, breed_detail_page.dart, add_breed_page.dart)
│       └── widgets/ (breed_card.dart, review_tile.dart, add_review_sheet.dart)
└── main.dart
```

## Cara Menjalankan Proyek
1. Buat project gratis di [Supabase](https://supabase.com).
2. Buka **SQL Editor** di Supabase Dashboard, lalu jalankan isi file `supabase_schema.sql`.
3. Buka **Project Settings → API**, salin **Project URL** dan **Anon / Publishable Key**, lalu masukkan ke `lib/core/config/supabase_config.dart`.
4. Jalankan perintah berikut:
   ```bash
   flutter pub get
   flutter run
   ```
