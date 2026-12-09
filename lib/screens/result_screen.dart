import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import 'leaderboard_screen.dart';
import 'quiz_screen.dart';
import '../theme/app_theme.dart';

class ResultScreen extends StatelessWidget {
  final String? saveError;
  const ResultScreen({super.key, this.saveError});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final skor = quiz.score;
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
              Text('${quiz.correct} dari ${quiz.total} soal benar'),
              const SizedBox(height: 8),
              Text(pesan, style: Theme.of(context).textTheme.titleLarge),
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