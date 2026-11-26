# Math Quiz (Flutter + Hive + Supabase)

Aplikasi kuis matematika interaktif yang telah dikonversi penuh dari Android Kotlin (Jetpack Compose) ke **Flutter**, dilengkapi penyimpanan lokal offline **Hive** dan sinkronisasi **Supabase** untuk Leaderboard & Bank Soal.

## Fitur Utama
- **Splash Screen & Main Menu**: Animasi maskot buku kawaii, simbol matematika mengambang, dan tombol **PLAY**, **HIGH SCORE**, serta **SETTINGS**.
- **3 Tingkat Kesulitan**:
  - **Easy** (Level 1): Penjumlahan & pengurangan dasar — `15s` / soal
  - **Medium** (Level 2): Perkalian & pembagian — `13s` / soal
  - **Hard** (Level 3): Perkalian & pembagian lanjutan — `10s` / soal
- **Quiz Interaktif & Audio**: Timer real-time, popup *Correct / Incorrect / Time's Up*, Pause menu, serta Background Music & SFX (`audioplayers`).
- **Hive (Local Storage)**:
  - Menyimpan High Score, riwayat kuis lengkap, nama pemain, dan pengaturan audio (Music & SFX) secara offline di perangkat.
  - Menyimpan antrean skor yang belum tersinkron (`syncedToCloud == false`).
- **Supabase (Cloud Leaderboard & Sync)**:
  - Mengirim skor ke tabel `leaderboard_scores` secara otomatis setelah kuis selesai (atau manual melalui tombol **Sync** di halaman High Score).
  - Menampilkan Global Leaderboard dengan filter `All / Easy / Medium / Hard`.
  - Mendukung bank soal dinamis opsional dari tabel `quiz_questions` dengan cache Hive & fallback 45 soal bawaan.

## Setup Supabase
1. Buka **Supabase Dashboard → SQL Editor**, lalu jalankan isi file [`supabase_schema.sql`](./supabase_schema.sql).
2. Hubungkan kredensial project Supabase Anda melalui salah satu cara berikut:
   - **Cara 1 (`--dart-define`)**:
     ```bash
     flutter run --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
     ```
   - **Cara 2 (Konstanta Config)**:
     Isi `_defaultSupabaseUrl` dan `_defaultSupabaseAnonKey` pada [`lib/config/supabase_config.dart`](./lib/config/supabase_config.dart).

> Jika kredensial Supabase belum diisi, aplikasi tetap berjalan lancar secara offline menggunakan **Hive**.

## Menjalankan & Pengujian
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
