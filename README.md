# QuizPyth

Aplikasi kuis berbasis Flutter dengan bank soal yang bisa dikelola sendiri oleh pengguna, penilaian otomatis, pembahasan, dan papan peringkat (leaderboard). Data disimpan permanen di Firebase.

> **UAS Pemrograman Mobile (SIF65005)** · Program Studi Sistem Informasi · UIN Sulthan Thaha Saifuddin Jambi

## Identitas

| Butir | Keterangan |
|---|---|
| Nama | **[ISI NAMA LENGKAP]** |
| NIM | **701240032** |
| Kelas | SI 5C |
| Mata kuliah | Pemrograman Mobile, Semester V |
| Dosen pengampu | Ahmad Nasukha, S.Hum., M.S.I |

## Masalah yang Diselesaikan

Latihan soal sering tersebar di banyak catatan dan grup chat, tanpa pembahasan dan tanpa cara mengukur kemajuan. QuizPyth menyatukan bank soal per kategori, kuis dengan pembahasan langsung setelah menjawab, serta peringkat dan riwayat skor agar belajar lebih terarah dan memotivasi.

Catatan: "Pyth" adalah nama brand aplikasi dan tidak berkaitan dengan bahasa pemrograman Python.

## Fitur

1. **Autentikasi**: registrasi, login, dan logout dengan Firebase Authentication.
2. **Kelola kategori dan bank soal (CRUD)**: tambah, lihat, ubah, hapus. Form tervalidasi dan ada dialog konfirmasi sebelum menghapus.
3. **Bermain kuis**: soal diacak, jawaban benar/salah langsung ditandai, pembahasan tampil setelah menjawab, skor akhir di halaman hasil.
4. **Leaderboard dan riwayat skor**: peringkat skor terbaik per kategori dan riwayat permainan pribadi.
5. **Penanganan keadaan**: tampilan loading, data kosong, dan galat (dengan tombol coba lagi).
6. **Hak akses data**: Firestore Security Rules membatasi ubah/hapus hanya untuk pembuat data.

## Screenshot

| Login | Daftar Kategori | Daftar Soal |
|---|---|---|
| ![Login](screenshots/01_login.png) | ![Kategori](screenshots/02_kategori.png) | ![Soal](screenshots/03_soal.png) |

| Form Soal | Kuis | Hasil |
|---|---|---|
| ![Form Soal](screenshots/04_form_soal.png) | ![Kuis](screenshots/05_kuis.png) | ![Hasil](screenshots/06_hasil.png) |

| Leaderboard |
|---|
| ![Leaderboard](screenshots/07_leaderboard.png) |

## Teknologi dan Paket

- **Flutter 3.x** dan **Dart 3.x** (null safety, Material 3)
- **Firebase Authentication** untuk login
- **Cloud Firestore** untuk penyimpanan data
- Paket pub.dev:
  - [`firebase_core`](https://pub.dev/packages/firebase_core)
  - [`firebase_auth`](https://pub.dev/packages/firebase_auth)
  - [`cloud_firestore`](https://pub.dev/packages/cloud_firestore)
  - [`provider`](https://pub.dev/packages/provider) (state management)
  - [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) (ikon aplikasi, dev dependency)
- Build APK release: GitHub Actions

## Struktur Folder

```
lib/
  models/       Category, Question, ScoreRecord (fromMap/toMap)
  services/     AuthService, FirestoreService
  providers/    AuthProvider, CategoryProvider, QuestionProvider,
                QuizProvider, ScoreProvider
  screens/      login, register, home, daftar soal, form soal,
                kuis, hasil, leaderboard
  widgets/      state_views, confirm_dialog, category_form_dialog
  main.dart
test/           unit test QuizProvider
```

## Struktur Data Firestore

| Koleksi | Isi |
|---|---|
| `users/{uid}` | nama, email, createdAt |
| `categories/{id}` | nama, deskripsi, createdBy |
| `questions/{id}` | categoryId, pertanyaan, opsi (4), indexJawaban, pembahasan, createdBy, createdAt |
| `scores/{id}` | uid, namaPemain, categoryId, skor, jumlahBenar, totalSoal, createdAt |

## Cara Menjalankan Proyek

Prasyarat: Flutter SDK terpasang dan `flutter doctor` tanpa masalah pada bagian Flutter.

```bash
git clone https://github.com/dafit1239-star/uas-mobile--701240032--quizpyth.git
cd uas-mobile--701240032--quizpyth
flutter pub get
flutter run -d chrome      # atau pilih perangkat Android
```

**Konfigurasi Firebase.** Repositori ini sudah menyertakan `lib/firebase_options.dart` dan `android/app/google-services.json` untuk project Firebase milik pemilik repositori, agar APK bisa dibangun otomatis di GitHub Actions. Keamanan data dijaga lewat Firestore Security Rules, bukan dengan menyembunyikan file tersebut. Untuk memakai project Firebase sendiri:

1. Buat project di [Firebase Console](https://console.firebase.google.com), aktifkan **Authentication (Email/Password)** dan **Cloud Firestore**.
2. Jalankan `dart pub global activate flutterfire_cli`, lalu `flutterfire configure`.
3. Pasang Security Rules Firestore sesuai kebutuhan (hanya pengguna login yang boleh membaca dan menulis; ubah/hapus hanya oleh pembuat data).

Menjalankan test:

```bash
flutter test
```

## Unduh APK dan Video

- **APK release (v1.0.0):** [GitHub Releases](https://github.com/dafit1239-star/uas-mobile--701240032--quizpyth/releases/tag/v1.0.0)
- **Video penjelasan:** **[TEMPEL TAUTAN VIDEO]**

## Akun Uji

| Email | Kata sandi |
|---|---|
| **[ISI EMAIL UJI]** | **[ISI KATA SANDI UJI]** |

## Sumber dan Atribusi

- Dokumentasi resmi [Flutter](https://docs.flutter.dev) dan [FlutterFire](https://firebase.flutter.dev)
- Paket pub.dev sebagaimana tercantum di atas
- Ikon aplikasi: **[ISI SUMBER/PEMBUAT IKON, mis. dibuat sendiri di Canva]**
- Pemakaian alat bantu AI (Claude) untuk membantu menulis kode dicatat pada laporan proyek.
