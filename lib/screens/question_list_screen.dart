import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../providers/auth_provider.dart';
import '../providers/question_provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/state_views.dart';
import 'import_questions_screen.dart';
import 'leaderboard_screen.dart';
import 'question_form_screen.dart';
import 'quiz_screen.dart';
import '../widgets/report_dialog.dart';
import '../widgets/user_avatar.dart';
import 'profile_screen.dart';
import 'question_ranking_screen.dart';

class QuestionListScreen extends StatefulWidget {
  final Category category;
  const QuestionListScreen({super.key, required this.category});

  @override
  State<QuestionListScreen> createState() => _QuestionListScreenState();
}

class _QuestionListScreenState extends State<QuestionListScreen> {
  void _peringkat(Question q) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuestionRankingScreen(question: q)),
    );
  }
  final _searchC = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<QuestionProvider>().listen(widget.category.id);
      }
    });
  }

  void _bukaProfil(String uid) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(uid: uid)),
    );
  }

  void _lapor(Question q) {
    showReportDialog(context, question: q, categoryName: widget.category.nama);
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  void _bukaForm([Question? q]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuestionFormScreen(category: widget.category, question: q),
      ),
    );
  }

  Future<void> _hapus(Question q) async {
    final ok = await konfirmasiHapus(
      context,
      judul: 'Hapus soal?',
      pesan: 'Soal ini akan dihapus permanen.',
    );
    if (!ok || !mounted) return;
    final err = await context.read<QuestionProvider>().delete(q.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'Soal dihapus')),
    );
  }

  Future<int?> _pilihJumlah(int total) {
    final opsi = <int>[
      for (final n in [5, 10, 20])
        if (n < total) n,
    ];
    return showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Pilih jumlah soal',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            for (final n in opsi)
              ListTile(
                leading: const Icon(Icons.bolt),
                title: Text('$n soal acak'),
                subtitle: const Text('Latihan singkat'),
                onTap: () => Navigator.pop(ctx, n),
              ),
            ListTile(
              leading: const Icon(Icons.all_inclusive),
              title: Text('Semua soal ($total)'),
              onTap: () => Navigator.pop(ctx, total),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _mulaiKuis() async {
    final qp = context.read<QuestionProvider>();
    final total = qp.items.length;
    if (total < QuizProvider.minSoal) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Minimal ${QuizProvider.minSoal} soal untuk memulai kuis.'),
        ),
      );
      return;
    }
    final pilihan = await _pilihJumlah(total);
    if (pilihan == null || !mounted) return;
    context.read<QuizProvider>().start(
          widget.category,
          qp.items,
          jumlah: pilihan >= total ? null : pilihan,
        );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QuizScreen()),
    );
  }

  Widget _kotakCari() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: TextField(
        controller: _searchC,
        onChanged: (v) => setState(() => _query = v.trim()),
        decoration: InputDecoration(
          hintText: 'Cari soal...',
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
    final qp = context.watch<QuestionProvider>();
    final uid = context.watch<AuthProvider>().user?.uid;
    final pemilikKategori = widget.category.createdBy == uid;

    final q = _query.toLowerCase();
    final hasil = qp.items
        .where((s) =>
            s.pertanyaan.toLowerCase().contains(q) ||
            s.opsi.any((o) => o.toLowerCase().contains(q)))
        .toList();

    Future<void> muatUlang() => context.read<QuestionProvider>().refresh();

    Widget body;
    if (qp.isLoading) {
      body = const LoadingView();
    } else if (qp.errorMessage != null) {
      body = PullToRefresh(
        onRefresh: muatUlang,
        child: ErrorView(
          message: qp.errorMessage!,
          onRetry: () => context.read<QuestionProvider>().retry(),
        ),
      );
    } else if (qp.items.isEmpty) {
      body = PullToRefresh(
        onRefresh: muatUlang,
        child: const EmptyView(
          icon: Icons.help_outline,
          message:
              'Belum ada soal di kategori ini.\nKetuk tombol + untuk menambah.',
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
                      message: 'Tidak ada soal untuk "$_query".',
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: muatUlang,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(12),
                      itemCount: hasil.length,
                      itemBuilder: (_, i) {
                        final s = hasil[i];
                        final nomor = qp.items.indexOf(s) + 1;
                        final milikSaya = s.createdBy == uid;
                        final bolehHapus = milikSaya || pemilikKategori;
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(child: Text('$nomor')),
                            title: Text(s.pertanyaan,
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Row(
                              children: [
                                Flexible(
                                  child: UploaderLine(
                                    uid: s.createdBy,
                                    onTap: () => _bukaProfil(s.createdBy),
                                  ),
                                ),
                                if (s.gambarBase64 != null &&
                                    s.gambarBase64!.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.image_outlined, size: 16),
                                ],
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'ubah') {
                                  _bukaForm(s);
                                } else if (v == 'hapus') {
                                  _hapus(s);
                                } else if (v == 'peringkat') {
                                  _peringkat(s);
                                } else {
                                  _lapor(s);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                    value: 'peringkat',
                                    child: Text('Peringkat soal')),
                                if (milikSaya)
                                  const PopupMenuItem(
                                      value: 'ubah', child: Text('Ubah')),
                                if (bolehHapus)
                                  const PopupMenuItem(
                                      value: 'hapus', child: Text('Hapus')),
                                if (!milikSaya)
                                  const PopupMenuItem(
                                      value: 'lapor', child: Text('Laporkan')),
                              ],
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
        title: Text(widget.category.nama),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add),
            tooltip: 'Impor soal massal',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ImportQuestionsScreen(category: widget.category),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.leaderboard),
            tooltip: 'Peringkat',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LeaderboardScreen(category: widget.category),
              ),
            ),
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah soal',
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar:
          (!qp.isLoading && qp.errorMessage == null && qp.items.isNotEmpty)
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FilledButton.icon(
                      onPressed: _mulaiKuis,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Mulai Kuis'),
                    ),
                  ),
                )
              : null,
    );
  }
}