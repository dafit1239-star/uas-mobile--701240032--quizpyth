import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_pyth/models/answer_record.dart';

AnswerRecord _a(String uid, bool benar, int ms) => AnswerRecord(
      id: '',
      questionId: 'q1',
      categoryId: 'c1',
      uid: uid,
      namaPemain: uid,
      benar: benar,
      waktuMs: ms,
      createdAt: DateTime(2026, 12, 15),
    );

void main() {
  group('PlayerQuestionStat', () {
    test('diurutkan dari jawaban benar tercepat', () {
      final r = PlayerQuestionStat.dariJawaban([
        _a('x', true, 5000),
        _a('y', true, 3000),
        _a('x', true, 2000),
        _a('z', false, 20000),
      ]);
      expect(r.map((e) => e.uid).toList(), ['x', 'y', 'z']);
      expect(r.first.bestMs, 2000);
      expect(r.first.attempts, 2);
      expect(r.last.bestMs, isNull);
    });

    test('akurasi pemain dihitung dari total benar', () {
      const s = UserStat(uid: 'u', nama: 'U', totalDijawab: 20, totalBenar: 15);
      expect(s.akurasi, 75);
    });
  });
}