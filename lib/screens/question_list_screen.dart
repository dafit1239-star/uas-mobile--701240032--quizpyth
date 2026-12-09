import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../providers/auth_provider.dart';
import '../providers/question_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/state_views.dart';
import 'question_form_screen.dart';
import '../providers/quiz_provider.dart';
import 'leaderboard_screen.dart';
import 'quiz_screen.dart';
import 'import_questions_screen.dart';

class QuestionListScreen extends StatefulWidget {
  final Category category;
  const QuestionListScreen({super.key, required this.category});

  @override
  State<QuestionListScreen> createState() => _QuestionListScreenState();
}

class _QuestionListScreenState extends State<QuestionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<QuestionProvider>().listen(widget.category.id);
      }
    });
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

    void _mulaiKuis() {
    final qp = context.read<QuestionProvider>();
    if (qp.items.length < QuizProvider.minSoal) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Minimal ${QuizProvider.minSoal} soal untuk memulai kuis.'),
        ),
      );
      return;
    }
    context.read<QuizProvider>().start(widget.category, qp.items);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QuizScreen()),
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

  @override
  Widget build(BuildContext context) {
    final qp = context.watch<QuestionProvider>();
    final uid = context.watch<AuthProvider>().user?.uid;
    final pemilikKategori = widget.category.createdBy == uid;

    Widget body;
    if (qp.isLoading) {
      body = const LoadingView();
    } else if (qp.errorMessage != null) {
      body = ErrorView(
        message: qp.errorMessage!,
        onRetry: () => context.read<QuestionProvider>().retry(),
      );
    } else if (qp.items.isEmpty) {
      body = const EmptyView(
        icon: Icons.help_outline,
        message: 'Belum ada soal di kategori ini.\nKetuk tombol + untuk menambah.',
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: qp.items.length,
        itemBuilder: (_, i) {
          final q = qp.items[i];
          final boleh = q.createdBy == uid || pemilikKategori;
          final huruf = String.fromCharCode(65 + q.indexJawaban);
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(q.pertanyaan,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text('Jawaban: $huruf. ${q.opsi[q.indexJawaban]}'),
              trailing: boleh
                  ? PopupMenuButton<String>(
                      onSelected: (v) =>
                          v == 'ubah' ? _bukaForm(q) : _hapus(q),
                      itemBuilder: (_) => [
                        if (q.createdBy == uid)
                          const PopupMenuItem(
                              value: 'ubah', child: Text('Ubah')),
                        const PopupMenuItem(
                            value: 'hapus', child: Text('Hapus')),
                      ],
                    )
                  : null,
            ),
          );
        },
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