import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import 'leaderboard_screen.dart';
import 'quiz_screen.dart';

class _Lencana {
  final IconData icon;
  final String label;
  const _Lencana(this.icon, this.label);
}

class ResultScreen extends StatelessWidget {
  final String? saveError;
  const ResultScreen({super.key, this.saveError});

  List<_Lencana> _lencana(QuizProvider quiz) {
    final skor = quiz.score;
    return [
      if (skor == 100) const _Lencana(Icons.emoji_events, 'Sempurna'),
      if (skor >= 80 && skor < 100)
        const _Lencana(Icons.workspace_premium, 'Ahli'),
      if (quiz.bestStreak >= 5)
        _Lencana(Icons.local_fire_department, 'Beruntun ${quiz.bestStreak}x'),
      if (quiz.total >= 5 && quiz.timeouts == 0)
        const _Lencana(Icons.bolt, 'Tanpa Telat'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final skor = quiz.score;
    final lencana = _lencana(quiz);
    final pesan = skor >= 80
        ? 'Luar biasa!'
        : skor >= 50
            ? 'Bagus, terus berlatih!'
            : 'Ayo coba lagi!';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Kuis'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(quiz.category?.nama ?? '',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Container(
                width: 150,
                height: 150,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.kuning,
                  border: Border.all(color: AppColors.biru, width: 6),
                ),
                child: Text(
                  '$skor',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.tinta,
                      ),
                ),
              ),
              const SizedBox(height: 12),
              Text('${quiz.correct} dari ${quiz.total} soal benar'),
              const SizedBox(height: 8),
              Text(pesan, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department,
                          size: 18, color: Colors.deepOrange),
                      const SizedBox(width: 4),
                      Text('Rentetan benar terpanjang: ${quiz.bestStreak}'),
                    ],
                  ),
                  if (quiz.timeouts > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_off_outlined, size: 18),
                        const SizedBox(width: 4),
                        Text('Waktu habis: ${quiz.timeouts}'),
                      ],
                    ),
                ],
              ),
              if (lencana.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final l in lencana)
                      Chip(
                        avatar: Icon(l.icon, size: 18, color: AppColors.tinta),
                        label: Text(l.label,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        backgroundColor: const Color(0xFFFFE8A3),
                        side: BorderSide.none,
                      ),
                  ],
                ),
              ],
              if (saveError != null) ...[
                const SizedBox(height: 16),
                Text(saveError!,
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.replay),
                  label: const Text('Main Lagi'),
                  onPressed: () {
                    context.read<QuizProvider>().restart();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.leaderboard),
                  label: const Text('Lihat Peringkat'),
                  onPressed: () {
                    final c = quiz.category;
                    if (c == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => LeaderboardScreen(category: c)),
                    );
                  },
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali ke daftar soal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}