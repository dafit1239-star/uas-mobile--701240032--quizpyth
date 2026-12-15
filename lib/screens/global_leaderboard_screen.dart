import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/ranking_provider.dart';
import '../widgets/state_views.dart';
import '../widgets/user_avatar.dart';
import 'profile_screen.dart';

class GlobalLeaderboardScreen extends StatefulWidget {
  const GlobalLeaderboardScreen({super.key});

  @override
  State<GlobalLeaderboardScreen> createState() =>
      _GlobalLeaderboardScreenState();
}

class _GlobalLeaderboardScreenState extends State<GlobalLeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<RankingProvider>().listenGlobal();
    });
  }

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<RankingProvider>();
    final uid = context.watch<AuthProvider>().user?.uid ?? '';
    final warna = [Colors.amber, Colors.blueGrey, Colors.brown];

    Widget body;
    if (rp.globalLoading) {
      body = const LoadingView();
    } else if (rp.globalError != null) {
      body = ErrorView(
        message: rp.globalError!,
        onRetry: () => context.read<RankingProvider>().listenGlobal(),
      );
    } else if (rp.global.isEmpty) {
      body = const EmptyView(
        icon: Icons.emoji_events_outlined,
        message: 'Belum ada data.\nSelesaikan satu kuis untuk masuk peringkat.',
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'Diurutkan dari jumlah soal yang paling banyak dijawab '
              '(50 teratas).',
              style: TextStyle(fontSize: 12),
            ),
          ),
          for (var i = 0; i < rp.global.length; i++)
            Card(
              color: rp.global[i].uid == uid
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              child: ListTile(
                leading: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    UserAvatar(uid: rp.global[i].uid, radius: 22),
                    if (i < 3)
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Icon(Icons.emoji_events,
                            size: 20, color: warna[i]),
                      ),
                  ],
                ),
                title: Text('${i + 1}. ${rp.global[i].nama}'),
                subtitle: Text('${rp.global[i].totalBenar} benar · '
                    'akurasi ${rp.global[i].akurasi}%'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${rp.global[i].totalDijawab}',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Text('soal', style: TextStyle(fontSize: 11)),
                  ],
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ProfileScreen(uid: rp.global[i].uid)),
                ),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Peringkat Umum')),
      body: body,
    );
  }
}