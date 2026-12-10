# TravelDiary — Final Project PPB

Aplikasi mobile jurnal perjalanan berbasis **Flutter (Material Design 3)** yang memungkinkan pengguna mencatat pengalaman perjalanan, mencari destinasi secara real-time, memantau statistik perjalanan, serta menyimpan data secara persisten di perangkat menggunakan SQLite.

---

## Fitur Utama

- **Manajemen Catatan Perjalanan (CRUD)**
  - Tambah, lihat, ubah, dan hapus catatan perjalanan lengkap dengan judul, deskripsi, lokasi, tanggal, serta lampiran foto (`DiaryFormScreen`, `DiaryDetailScreen`).
- **Beranda & Daftar Catatan**
  - Tampilan kartu foto *full-bleed* dengan efek gradasi bawah serta daftar catatan yang terorganisir (`HomeScreen`, `DiaryListScreen`).
- **Eksplorasi Destinasi (REST API)**
  - Pencarian lokasi/destinasi secara langsung menggunakan **Open-Meteo Geocoding API** (`ExploreScreen`).
- **Statistik Perjalanan**
  - Ringkasan dan visualisasi statistik aktivitas perjalanan pengguna (`StatisticsScreen`).
- **Pengaturan & Dukungan Tema (Bright & Dark Mode)**
  - Pengaturan preferensi aplikasi dan pergantian tema terang/gelap yang tersimpan di `SharedPreferences` (`SettingsScreen`, `ThemeProvider`).
- **Navigasi Modern (`MainShell`)**
  - Navigasi utama berbasis 4-tab *bottom navigation bar* dengan tombol aksi tambah (`+`) di bagian tengah.

---

## Pembaruan Terakhir (Changelog / Update)

- **Refaktor UI ke Gaya Glassmorphic:** Penambahan komponen `GlassContainer` (`ClipRRect` + `BackdropFilter`) dan kartu foto *full-bleed* pada `DiaryCard`.
- **Sistem Warna Baru (`TravelColorTokens`):** Penerapan palet 7 warna aksen (`#FA9203`, `#E14F08`, `#B31A15`, `#6D0E4E`, `#462969`, `#4A4F9E`, `#4F7ABB`) pada permukaan **Bright Mode** (`#F8F9FB` / `#FFFFFF`) dan **Dark Mode** (`#121316` / `#1C1E24`).
- **Perbaikan Kode & Pengujian:** Pembersihan seluruh warning/error hasil `flutter analyze` pada `app_theme.dart`, `diary_card.dart`, `glass_container.dart`, dan `widget_test.dart`.

---

## Tech Stack & Arsitektur

- **Framework:** Flutter `3.50.2` (Dart `3.14.2`)
- **UI System:** Material Design 3
- **State Management:** `Provider` (`DiaryProvider`, `ThemeProvider`)
- **Database & Penyimpanan Lokal:** SQLite (`SqliteDiaryRepository`) & `SharedPreferences`
- **Eksternal API:** `https://geocoding-api.open-meteo.com`

### Struktur Direktori (`lib/`)

```text
lib/
├── main.dart                     # Entry point aplikasi
├── app.dart                      # Konfigurasi MaterialApp, tema, dan routing
├── data/
│   └── diary_repository.dart     # Implementasi akses database SQLite
├── models/
│   └── diary.dart                # Model data entitas Diary
├── providers/
│   ├── diary_provider.dart       # State management daftar & operasi CRUD diary
│   └── theme_provider.dart       # State management Bright/Dark Mode
├── screens/
│   ├── home_screen.dart          # Halaman beranda & ringkasan catatan terbaru
│   ├── diary_list_screen.dart    # Daftar seluruh catatan perjalanan
│   ├── diary_detail_screen.dart  # Detail catatan perjalanan
│   ├── diary_form_screen.dart    # Form tambah & edit catatan
│   ├── explore_screen.dart       # Pencarian destinasi via REST API
│   ├── statistics_screen.dart    # Halaman statistik perjalanan
│   └── settings_screen.dart      # Halaman pengaturan & tema
├── theme/
│   └── app_theme.dart            # Definisi TravelColorTokens & ThemeData
└── widgets/
    ├── diary_card.dart           # Kartu tampilan catatan perjalanan
    └── glass_container.dart      # Komponen efek glassmorphism
