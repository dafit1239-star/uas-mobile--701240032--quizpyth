# QuizPyth

Aplikasi kuis pilihan ganda berbasis Flutter dan Firebase. Pengguna bisa membuat
bank soal, memainkan kuis, dan bersaing di papan peringkat.

**Masalah yang diselesaikan:** 
Belajar mandiri dan persiapan ujian sering kali terhambat karena bank soal latihan tersebar di berbagai sumber dan sulit diakses secara terstruktur. QuizPyth hadir sebagai platform terpusat berbasis mobile yang memungkinkan pengguna membuat, mengelola, mengimpor, dan membagikan soal latihan dengan mudah. Selain itu, fitur gamifikasi seperti timer, streak, lencana, dan papan peringkat membantu menjaga motivasi belajar pengguna secara interaktif.

## Identitas
- Nama: M.Dafit Irwansyah
- NIM: 701240032
- Kelas: SI 5B
- Mata kuliah: Pemrograman Mobile
- Dosen: Ahmad Nasukha, S.Hum., M.S.I

## Fitur
- Registrasi, login, dan logout (Firebase Authentication)
- CRUD kategori dan soal, dengan validasi dan konfirmasi hapus
- Gambar pada soal
- Impor soal massal lewat copy-paste
- Kuis dengan timer, getaran, pembahasan, streak, dan lencana
- Papan peringkat, riwayat skor, dan grafik perkembangan
- Pencarian, pilihan jumlah soal, dan tarik untuk memuat ulang
- Foto profil dan profil pengunggah soal
- Pelaporan soal dan halaman moderasi admin

## Screenshot
| Login | Daftar soal | Buat Soal |
|---|---|---|
| ![](screenshots/01_login.jpeg) | ![](screenshots/02_daftar-soal.jpeg) | ![](screenshots/03_buat-soal.jpeg) |
| import | hasil quiz | leaderboard |
|---|---|---|
| ![](screenshots/04_import-soal-masal.jpeg) | ![](screenshots/05_hasil-quiz.jpeg) | ![](screenshots/06_leaderboard.jpeg) |
| mulai quiz |
|---|
| ![](screenshots/07_mulai-quiz.jpeg) |

## Teknologi
- Flutter 3.24.0, Dart 3.5.0, Material 3
- Paket: firebase_core, firebase_auth, cloud_firestore, provider, image_picker,
  flutter_launcher_icons
- Backend: Firebase Authentication dan Cloud Firestore
- Build APK: GitHub Actions

## Cara menjalankan
1. `git clone [url repositori]`
2. `flutter pub get`
3. `flutter run`
Konfigurasi Firebase (`google-services.json` dan `firebase_options.dart`) sudah
disertakan. Keamanan data dijaga lewat Firestore Security Rules.

## Unduh
https://github.com/dafit1239-star/uas-mobile-701240032-quizpyth/releases/download/v1.0.0/QuizPyth_701240032_v1.0.0.apk 

https://drive.google.com/drive/folders/1Qyyu7thYQg6FvbtNkY0-MzhKfwtmUYVG?usp=drive_link

## Sumber
Paket dari pub.dev, ikon Material, dan Gemini untuk Logo.
Pemakaian alat bantu AI (Claude) untuk membantu menulis kode dicatat pada laporan proyek..