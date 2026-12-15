import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/score_record.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/score_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/question_image.dart';
import 'result_screen.dart';
import '../widgets/report_dialog.dart';
import '../providers/ranking_provider.dart';
import '../services/sound_service.dart';
import 'question_ranking_screen.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import '../providers/settings_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int detikPerSoal = 20;

  Timer? _timer;
  int _sisa = detikPerSoal;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _mulaiTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Menyamakan status bisu dengan pilihan pengguna, lalu memutar suara.
  void _bunyi(Future<void> Function() putar) {
    SoundService.instance.enabled = context.read<SettingsProvider>().soundOn;
    putar();
  }

  void _mulaiTimer() {
    _timer?.cancel();
    _sisa = detikPerSoal;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_sisa <= 1) {
        t.cancel();
        setState(() => _sisa = 0);
        final quiz = context.read<QuizProvider>();
        if (!quiz.answered) {
          quiz.timeUp(waktuMs: detikPerSoal * 1000);
          HapticFeedback.heavyImpact();
          _bunyi(SoundService.instance.playTimeout);
        }
        return;
      }
      setState(() => _sisa--);
    });
  }

  void _jawab(int i) {
    final quiz = context.read<QuizProvider>();
    if (quiz.answered) return;
    _timer?.cancel();
    final benar = i == quiz.current.indexJawaban;
    quiz.answer(i);
    _bunyi(benar
        ? SoundService.instance.playBenar
        : SoundService.instance.playSalah);
    if (benar) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void _berikutnya() {
    context.read<QuizProvider>().next();
    _mulaiTimer();
  }

  Future<bool> _konfirmasiKeluar() async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari kuis?'),
        content: const Text('Progres kuis ini tidak akan disimpan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjut main'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    return hasil ?? false;
  }
  Future<void> _selesai() async {
    _timer?.cancel();
    final quiz = context.read<QuizProvider>();
    final auth = context.read<AuthProvider>();
    final scores = context.read<ScoreProvider>();
    final ranking = context.read<RankingProvider>();
    setState(() => _saving = true);

    final record = ScoreRecord(
      id: '',
      uid: auth.user!.uid,
      namaPemain: auth.displayName,
      categoryId: quiz.category!.id,
      skor: quiz.score,
      jumlahBenar: quiz.correct,
      totalSoal: quiz.total,
      createdAt: DateTime.now(),
    );
    final err = await scores.add(record);
        final errStat = await ranking.simpanJawaban(
      uid: auth.user!.uid,
      nama: auth.displayName,
      categoryId: quiz.category!.id,
      hasil: List.of(quiz.results),
    );
    if (errStat != null) debugPrint('Statistik jawaban: $errStat');
    if (!mounted) return;
    _bunyi(SoundService.instance.playFinish);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(saveError: err)),
    );
  }

  Color? _warna(QuizProvider quiz, int i) {
    if (!quiz.answered) return null;
    if (i == quiz.current.indexJawaban) return Colors.green.shade100;
    if (i == quiz.selected) return Colors.red.shade100;
    return null;
  }

  Widget? _ikon(QuizProvider quiz, int i) {
    if (!quiz.answered) return null;
    if (i == quiz.current.indexJawaban) {
      return const Icon(Icons.check_circle, color: Colors.green);
    }
    if (i == quiz.selected) return const Icon(Icons.cancel, color: Colors.red);
    return null;
  }

  String _judulUmpanBalik(QuizProvider quiz) {
    if (quiz.timedOut) return 'Waktu habis!';
    return quiz.selected == quiz.current.indexJawaban
        ? 'Benar!'
        : 'Kurang tepat';
  }

  Widget _penghitungWaktu(QuizProvider quiz) {
    final aktif = !quiz.answered;
    final genting = aktif && _sisa <= 5;
    final warna = genting
        ? Theme.of(context).colorScheme.error
        : (aktif ? AppColors.biru : Colors.grey);
    return Row(
      children: [
        Icon(Icons.timer_outlined, size: 20, color: warna),
        const SizedBox(width: 6),
        Text(
          '$_sisa detik',
          style: TextStyle(fontWeight: FontWeight.w800, color: warna),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: LinearProgressIndicator(
            value: _sisa / detikPerSoal,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: warna,
            backgroundColor: const Color(0xFFD7E6FF),
          ),
        ),
        if (quiz.streak >= 2) ...[
          const SizedBox(width: 12),
          const Icon(Icons.local_fire_department,
              size: 20, color: Colors.deepOrange),
          Text(
            '${quiz.streak}',
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: Colors.deepOrange),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final q = quiz.current;
    final soundOn = context.watch<SettingsProvider>().soundOn;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final keluar = await _konfirmasiKeluar();
        if (keluar && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Soal ${quiz.currentIndex + 1} dari ${quiz.total}'),
          actions: [
            IconButton(
              tooltip: soundOn ? 'Matikan suara' : 'Nyalakan suara',
              icon: Icon(soundOn ? Icons.volume_up : Icons.volume_off),
              onPressed: () => context.read<SettingsProvider>().toggleSound(),
            ),
          ],
        ),
        body: Column(
          children: [
            LinearProgressIndicator(
              value: (quiz.currentIndex + 1) / quiz.total,
              minHeight: 8,
              color: AppColors.kuning,
              backgroundColor: const Color(0xFFD7E6FF),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _penghitungWaktu(quiz),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(q.pertanyaan,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  if (q.gambarBase64 != null &&
                      q.gambarBase64!.isNotEmpty) ...[
                    QuestionImage(base64: q.gambarBase64!),
                    const SizedBox(height: 16),
                  ],
                  for (var i = 0; i < q.opsi.length; i++)
                    Card(
                      color: _warna(quiz, i),
                      child: ListTile(
                        leading: CircleAvatar(
                            child: Text(String.fromCharCode(65 + i))),
                        title: Text(q.opsi[i]),
                        trailing: _ikon(quiz, i),
                        onTap: () => _jawab(i),
                      ),
                    ),
                  if (quiz.answered) ...[
                    const SizedBox(height: 8),
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _judulUmpanBalik(quiz),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(q.pembahasan),
                            if (q.createdBy !=
                                context.read<AuthProvider>().user?.uid)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => showReportDialog(
                                    context,
                                    question: q,
                                    categoryName: quiz.category?.nama ?? '',
                                  ),
                                  icon: const Icon(Icons.flag_outlined, size: 18),
                                  label: const Text('Laporkan soal'),
                                ),
                              ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        QuestionRankingScreen(question: q),
                                  ),
                                ),
                                icon: const Icon(Icons.leaderboard, size: 18),
                                label: const Text('Peringkat soal ini'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: (!quiz.answered || _saving)
                        ? null
                        : (quiz.isLast ? _selesai : _berikutnya),
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(quiz.isLast ? 'Lihat Hasil' : 'Soal Berikutnya'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}