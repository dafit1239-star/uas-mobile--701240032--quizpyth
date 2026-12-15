import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/state_views.dart';
import 'question_list_screen.dart';
import '../providers/profile_provider.dart';
import '../providers/report_provider.dart';
import '../widgets/user_avatar.dart';
import 'profile_screen.dart';
import 'reports_screen.dart';
import 'global_leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchC = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final profile = context.read<ProfileProvider>();
      final reports = context.read<ReportProvider>();
      context.read<CategoryProvider>().listen();
      final uid = auth.user?.uid;
      if (uid == null) return;
      context.read<StatsProvider>().listen(uid);
      await profile.loadSession(uid, nama: auth.displayName);
      if (profile.isAdmin) {
        reports.listen();
      } else {
        reports.stop();
      }
    });
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  Future<void> _hapus(Category c) async {
    final ok = await konfirmasiHapus(
      context,
      judul: 'Hapus kategori?',
      pesan:
          'Kategori "${c.nama}" beserta semua soal di dalamnya akan dihapus permanen.',
    );
    if (!ok || !mounted) return;
    final err = await context.read<CategoryProvider>().delete(c.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'Kategori dihapus')),
    );
  }

  Widget _kotakCari() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: TextField(
        controller: _searchC,
        onChanged: (v) => setState(() => _query = v.trim()),
        decoration: InputDecoration(
          hintText: 'Cari kategori...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    _searchC.clear();
                    setState(() => _query = '');
                  },
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cat = context.watch<CategoryProvider>();
    final stats = context.watch<StatsProvider>();
    final uid = auth.user?.uid;
    final isAdmin = context.watch<ProfileProvider>().isAdmin;
    final nBaru = context.watch<ReportProvider>().baru;

    final q = _query.toLowerCase();
    final hasil = cat.items
        .where((c) =>
            c.nama.toLowerCase().contains(q) ||
            c.deskripsi.toLowerCase().contains(q))
        .toList();

    Future<void> muatUlang() => context.read<CategoryProvider>().refresh();

    Widget body;
    if (cat.isLoading) {
      body = const LoadingView();
    } else if (cat.errorMessage != null) {
      body = PullToRefresh(
        onRefresh: muatUlang,
        child: ErrorView(
          message: cat.errorMessage!,
          onRetry: () => context.read<CategoryProvider>().listen(),
        ),
      );
    } else if (cat.items.isEmpty) {
      body = PullToRefresh(
        onRefresh: muatUlang,
        child: const EmptyView(
          icon: Icons.category_outlined,
          message: 'Belum ada kategori.\nKetuk tombol + untuk menambah.',
        ),
      );
    } else {
      body = Column(
        children: [
          _kotakCari(),
          Expanded(
            child: hasil.isEmpty
                ? PullToRefresh(
                    onRefresh: muatUlang,
                    child: EmptyView(
                      icon: Icons.search_off,
                      message: 'Tidak ada kategori untuk "$_query".',
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: muatUlang,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(12),
                      itemCount: hasil.length,
                      itemBuilder: (_, i) {
                        final c = hasil[i];
                        final milikSaya = c.createdBy == uid;
                        final jumlah = stats.countOf(c.id);
                        final terbaik = stats.bestOf(c.id);
                        return Card(
                          child: ListTile(
                            leading:
                                const CircleAvatar(child: Icon(Icons.folder)),
                            title: Text(c.nama),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.deskripsi,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 2,
                                  children: [
                                    _Info(Icons.help_outline, '$jumlah soal'),
                                    _Info(
                                      Icons.emoji_events_outlined,
                                      terbaik == null
                                          ? 'Belum dimainkan'
                                          : 'Skor terbaikmu: $terbaik',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: milikSaya
                                ? PopupMenuButton<String>(
                                    onSelected: (v) {
                                      if (v == 'ubah') {
                                        showCategoryFormDialog(context,
                                            category: c);
                                      } else {
                                        _hapus(c);
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                          value: 'ubah', child: Text('Ubah')),
                                      PopupMenuItem(
                                          value: 'hapus',
                                          child: Text('Hapus')),
                                    ],
                                  )
                                : null,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuestionListScreen(category: c),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, ${auth.displayName}'),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Laporan konten',
              icon: Badge(
                isLabelVisible: nBaru > 0,
                label: Text('$nBaru'),
                child: const Icon(Icons.flag_outlined),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              ),
            ),
          IconButton(
            tooltip: 'Profil saya',
            icon: UserAvatar(uid: uid ?? '', radius: 14),
            onPressed: uid == null
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ProfileScreen(uid: uid)),
                    ),
          ),
          IconButton(
            tooltip: 'Peringkat umum',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const GlobalLeaderboardScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah kategori',
        onPressed: () => showCategoryFormDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Info(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}