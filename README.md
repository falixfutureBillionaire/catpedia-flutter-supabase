# CatPedia

Aplikasi mobile berbasis **Flutter** untuk katalog ras kucing dan ulasan komunitas, terintegrasi dengan remote database **Supabase (PostgreSQL)** menggunakan **Riverpod** dan **Clean Architecture**.

## Identitas Mahasiswa
| Keterangan | Detail |
| --- | --- |
| **Nama** | Falix Iqbal Wahyudi |
| **NIM** | 24552011175 |
| **Kelas** | TIF RM 24B |
| **Program Studi** | Teknik Informatika |
| **Universitas** | Universitas Teknologi Bandung |
| **Mata Kuliah** | Pemrograman Mobile II (IF-024) |
| **Dosen Pengampu** | Andri Nugraha Ramdhon, S.Kom., M.Kom. |

## Video Demonstrasi
- **Video Demo (Google Drive):** [Tonton Demo App.mp4](https://drive.google.com/file/d/1Z0WSoeQeRiX6XEu1HD5vty6vlApVxCRA/view?usp=sharing)

## Fitur Utama
- **Katalog Ras Kucing:** Mengambil 31+ data ras kucing dari tabel `cat_breeds` di Supabase lengkap dengan foto *full body*, asal, tingkat perawatan, usia, dan karakter.
- **Pencarian & Filter Dinamis:** Pencarian langsung dari AppBar, toggle favorit, serta filter tingkat perawatan (`Mudah`, `Sedang`, `Intensif`).
- **Favorit Real-Time:** Menandai atau menghapus favorit langsung ke Supabase dengan *optimistic update*.
- **Tambah & Hapus Ras:** Formulir tervalidasi untuk menambah ras kucing baru ke `cat_breeds` serta hapus data (*cascade delete*).
- **Ulasan Komunitas:** Membaca, menulis (dengan rating 1-5), dan menghapus ulasan per ras pada tabel relasional `breed_reviews`.
- **Loading & Error Handling:** Penanganan status pemuatan dan kesalahan jaringan dengan tombol coba lagi.

## Tangkapan Layar
| Halaman Utama | Pencarian | Tambah Ras | Detail & Ulasan |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_home.jpg" width="180" alt="Home" /> | <img src="docs/screenshots/02_search.jpg" width="180" alt="Search" /> | <img src="docs/screenshots/03_add_breed.jpg" width="180" alt="Add Breed" /> | <img src="docs/screenshots/04_detail_reviews.jpg" width="180" alt="Detail & Reviews" /> |

**Bukti Database Supabase (`cat_breeds`):**

<img src="docs/screenshots/05_supabase_db.jpg" width="760" alt="Supabase Table Editor" />

## Teknologi & Arsitektur
- **Framework:** Flutter (Dart)
- **Remote Database:** Supabase (`supabase_flutter`, Cloud PostgreSQL & PostgREST API)
- **State Management:** Flutter Riverpod 3 (`AsyncNotifierProvider`, `NotifierProvider`, `FutureProvider.family`)
- **Arsitektur:** Clean Architecture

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

## Cara Menjalankan
1. Jalankan skrip `supabase_schema.sql` di SQL Editor Supabase.
2. Sesuaikan URL dan Publishable Key pada `lib/core/config/supabase_config.dart`.
3. Jalankan perintah berikut:
   ```bash
   flutter pub get
   flutter run
   ```
