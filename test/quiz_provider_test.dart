import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_pyth/models/category.dart' as model;
import 'package:quiz_pyth/models/question.dart';
import 'package:quiz_pyth/providers/quiz_provider.dart';

void main() {
  final kategori = model.Category(
    id: 'c1',
    nama: 'Dasar',
    deskripsi: 'Kategori uji',
    createdBy: 'u1',
  );

  List<Question> soal(int n) => List.generate(
        n,
        (i) => Question(
          id: 'q$i',
          categoryId: 'c1',
          pertanyaan: 'Pertanyaan ke-$i',
          opsi: const ['A', 'B', 'C', 'D'],
          indexJawaban: 0,
          pembahasan: 'Pembahasan',
          createdBy: 'u1',
          createdAt: DateTime(2026, 12, 8),
        ),
      );

  group('QuizProvider', () {
    test('start menyiapkan soal dan mengatur ulang status', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      expect(quiz.total, 3);
      expect(quiz.currentIndex, 0);
      expect(quiz.correct, 0);
      expect(quiz.answered, false);
    });

    test('jawaban benar menambah skor', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      quiz.answer(0);
      expect(quiz.correct, 1);
      expect(quiz.score, 33);
    });

    test('jawaban salah tidak menambah skor', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      quiz.answer(1);
      expect(quiz.correct, 0);
      expect(quiz.answered, true);
    });

    test('soal tidak bisa dijawab dua kali', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      quiz.answer(1);
      quiz.answer(0);
      expect(quiz.selected, 1);
      expect(quiz.correct, 0);
    });

    test('semua jawaban benar menghasilkan skor 100', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      for (var i = 0; i < 3; i++) {
        quiz.answer(0);
        if (!quiz.isLast) quiz.next();
      }
      expect(quiz.score, 100);
    });

    test('restart mengatur ulang permainan', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      quiz.answer(0);
      quiz.next();
      quiz.restart();
      expect(quiz.currentIndex, 0);
      expect(quiz.correct, 0);
      expect(quiz.answered, false);
      expect(quiz.total, 3);
    });

    test('jumlah membatasi banyak soal yang dimainkan', () {
      final quiz = QuizProvider()..start(kategori, soal(10), jumlah: 5);
      expect(quiz.total, 5);
      quiz.restart();
      expect(quiz.total, 5);
    });

    test('tanpa jumlah memakai semua soal', () {
      final quiz = QuizProvider()..start(kategori, soal(10));
      expect(quiz.total, 10);
    });

    test('streak bertambah saat benar beruntun dan reset saat salah', () {
      final quiz = QuizProvider()..start(kategori, soal(5));
      quiz.answer(0);
      quiz.next();
      quiz.answer(0);
      quiz.next();
      expect(quiz.streak, 2);
      quiz.answer(1);
      expect(quiz.streak, 0);
      expect(quiz.bestStreak, 2);
    });

    test('waktu habis dihitung salah dan memutus streak', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      quiz.answer(0);
      quiz.next();
      quiz.timeUp();
      expect(quiz.answered, true);
      expect(quiz.timedOut, true);
      expect(quiz.selected, isNull);
      expect(quiz.correct, 1);
      expect(quiz.streak, 0);
      expect(quiz.timeouts, 1);
      quiz.timeUp(); // dipanggil lagi tidak menambah hitungan
      expect(quiz.timeouts, 1);
    });

    test('hasil tiap soal dicatat termasuk waktu', () {
      final quiz = QuizProvider()..start(kategori, soal(3));
      quiz.answer(0, waktuMs: 1500);
      quiz.next();
      quiz.answer(1, waktuMs: 2500);
      quiz.next();
      quiz.timeUp(waktuMs: 20000);
      expect(quiz.results.length, 3);
      expect(quiz.results[0].benar, true);
      expect(quiz.results[0].waktuMs, 1500);
      expect(quiz.results[1].benar, false);
      expect(quiz.results[2].benar, false);
      expect(quiz.results[2].waktuMs, 20000);
    });
  });
}