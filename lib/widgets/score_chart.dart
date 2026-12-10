import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Grafik batang sederhana. [scores] berurutan dari yang paling lama ke terbaru.
class ScoreBarChart extends StatelessWidget {
  final List<int> scores;
  const ScoreBarChart({super.key, required this.scores});

  @override
  Widget build(BuildContext context) {
    if (scores.isEmpty) return const SizedBox.shrink();
    final rata = (scores.reduce((a, b) => a + b) / scores.length).round();
    final terbaik = scores.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perkembangan skor (${scores.length} permainan terakhir)',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text('Rata-rata $rata  ·  Terbaik $terbaik'),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < scores.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${scores[i]}',
                                style: const TextStyle(fontSize: 11)),
                            const SizedBox(height: 2),
                            Container(
                              height: 4 + scores[i].clamp(0, 100) * 0.96,
                              decoration: BoxDecoration(
                                color: scores[i] >= 80
                                    ? AppColors.kuning
                                    : AppColors.biru,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${i + 1}',
                                style: const TextStyle(fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Batang kuning = skor 80 ke atas',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}