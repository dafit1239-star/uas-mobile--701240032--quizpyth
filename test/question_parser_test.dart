import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_pyth/utils/question_parser.dart';

void main() {
  group('QuestionParser', () {
    test('format standar terbaca', () {
      const teks = '''
Apa ibu kota Indonesia?
A. Bandung
B. Jakarta
C. Medan
D. Surabaya
Jawaban: B
Pembahasan: Jakarta adalah ibu kota.
''';
      final r = QuestionParser.parse(teks);
      expect(r.galat, isEmpty);
      expect(r.soal.length, 1);
      expect(r.soal.first.indexJawaban, 1);
      expect(r.soal.first.opsi[1], 'Jakarta');
    });

    test('format markdown dengan jawaban satu baris terbaca', () {
      const teks = '''
**1. Struktur kontrol untuk mengulang perintah disebut...**
A. Percabangan
B. Perulangan
C. Fungsi
D. Array
**Jawaban: B.** Pembahasan: Perulangan menjalankan blok kode berkali-kali.
''';
      final r = QuestionParser.parse(teks);
      expect(r.galat, isEmpty);
      expect(r.soal.first.pertanyaan.startsWith('Struktur'), true);
      expect(r.soal.first.indexJawaban, 1);
    });

    test('blok tanpa jawaban dilaporkan sebagai galat', () {
      const teks = '''
Pertanyaan tanpa jawaban?
A. a1
B. b1
C. c1
D. d1
''';
      final r = QuestionParser.parse(teks);
      expect(r.soal, isEmpty);
      expect(r.galat.length, 1);
    });
  });
}