import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/score_record.dart';
import '../providers/auth_provider.dart';
import '../providers/score_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/score_chart.dart';
import '../widgets/state_views.dart';
import '../widgets/user_avatar.dart';
import 'profile_screen.dart';

String _tanggal(DateTime d) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(d.day)}/${dua(d.month)}/${d.year} ${dua(d.hour)}:${dua(d.minute)}';
}

class LeaderboardScreen extends StatefulWidget {
  final Category category;
  const LeaderboardScreen({super.key, required this.category});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ScoreProvider>().listen(widget.category.id);
    });
  }

  Widget _daftar(
    ScoreProvider sp,
    List<ScoreRecord> data,
    String pesanKosong,
    Widget Function(ScoreRecord, int) item, {
    Widget? header,
  }) {
    if (sp.isLoading) return const LoadingView();
    if (sp.errorMessage != null) {
      return ErrorView(
        message: sp.errorMessage!,
        onRetry: () => context.read<ScoreProvider>().retry(),
      );
    }
    if (data.isEmpty) {
      return EmptyView(icon: Icons.emoji_events_outlined, message: pesanKosong);
    }
    final offset = header == null ? 0 : 1;
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: data.length + offset,
      itemBuilder: (_, i) {
        if (header != null && i == 0) return header;
        return item(data[i - offset], i - offset);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ScoreProvider>();
    final uid = context.watch<AuthProvider>().user?.uid ?? '';
    final riwayat = sp.historyOf(uid); // terbaru dulu
    final untukGrafik =
        riwayat.take(10).toList().reversed.map((s) => s.skor).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Peringkat: ${widget.category.nama}'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppColors.kuning,
            tabs: [Tab(text: 'Peringkat'), Tab(text: 'Riwayat Saya')],
          ),
        ),
        body: TabBarView(
          children: [
            _daftar(
              sp,
              sp.leaderboard,
              'Belum ada yang bermain.\nJadilah yang pertama!',
              (s, i) => Card(
                color: s.uid == uid
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                child: ListTile(
                  leading: UserAvatar(uid: s.uid, radius: 22),
                  title: Text('${i + 1}. ${s.namaPemain}'),
                  subtitle: Text('${s.jumlahBenar}/${s.totalSoal} benar'),
                  trailing: Text('${s.skor}',
                      style: Theme.of(context).textTheme.titleLarge),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ProfileScreen(uid: s.uid)),
                  ),
                ),
              ),
            ),
            _daftar(
              sp,
              riwayat,
              'Anda belum pernah memainkan kategori ini.',
              (s, i) => Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text('Skor ${s.skor}'),
                  subtitle: Text(
                      '${s.jumlahBenar}/${s.totalSoal} benar · ${_tanggal(s.createdAt)}'),
                ),
              ),
              header: ScoreBarChart(scores: untukGrafik),
            ),
          ],
        ),
      ),
    );
  }
}