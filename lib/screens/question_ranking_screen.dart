import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/answer_record.dart';
import '../models/question.dart';
import '../providers/auth_provider.dart';
import '../providers/ranking_provider.dart';
import '../widgets/state_views.dart';
import '../widgets/user_avatar.dart';
import 'profile_screen.dart';

String _detik(int ms) => '${(ms / 1000).toStringAsFixed(1)} dtk';

class QuestionRankingScreen extends StatefulWidget {
  final Question question;
  const QuestionRankingScreen({super.key, required this.question});

  @override
  State<QuestionRankingScreen> createState() => _QuestionRankingScreenState();
}

class _QuestionRankingScreenState extends State<QuestionRankingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RankingProvider>().listenQuestion(widget.question.id);
      }
    });
  }

  Widget _tile(PlayerQuestionStat s, int i, String uid) {
    final juara = s.bestMs != null && i < 3;
    final warna = [Colors.amber, Colors.blueGrey, Colors.brown];
    return Card(
      color: s.uid == uid
          ? Theme.of(context).colorScheme.primaryContainer
          : null,
      child: ListTile(
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(uid: s.uid, radius: 22),
            if (juara)
              Positioned(
                right: -4,
                bottom: -4,
                child: Icon(Icons.emoji_events, size: 20, color: warna[i]),
              ),
          ],
        ),
        title: Text('${i + 1}. ${s.nama}'),
        subtitle: Text('${s.correct} benar dari ${s.attempts} percobaan'),
        trailing: Text(
          s.bestMs == null ? 'Belum benar' : _detik(s.bestMs!),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProfileScreen(uid: s.uid)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<RankingProvider>();
    final uid = context.watch<AuthProvider>().user?.uid ?? '';
    final data = rp.questionRanking;

    Widget body;
    if (rp.questionLoading) {
      body = const LoadingView();
    } else if (rp.questionError != null) {
      body = ErrorView(
        message: rp.questionError!,
        onRetry: () => context.read<RankingProvider>().retryQuestion(),
      );
    } else if (data.isEmpty) {
      body = const EmptyView(
        icon: Icons.emoji_events_outlined,
        message: 'Belum ada yang menjawab soal ini.\nJadilah yang pertama!',
      );
    } else {
      final akurasi = rp.totalPercobaan == 0
          ? 0
          : ((rp.totalBenar / rp.totalPercobaan) * 100).round();
      body = ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.question.pertanyaan,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text('${data.length} pemain · ${rp.totalPercobaan} percobaan '
                      '· $akurasi% benar'),
                  const Text(
                    'Peringkat diurutkan dari jawaban benar tercepat.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          for (var i = 0; i < data.length; i++) _tile(data[i], i, uid),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Peringkat Soal')),
      body: body,
    );
  }
}