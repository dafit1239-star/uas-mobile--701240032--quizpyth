import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/content_report.dart';
import '../providers/report_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/question_image.dart';
import '../widgets/state_views.dart';
import '../widgets/user_avatar.dart';
import 'profile_screen.dart';

String _tgl(DateTime d) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(d.day)}/${dua(d.month)}/${d.year} ${dua(d.hour)}:${dua(d.minute)}';
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<ReportProvider>();
    final baru = rp.items.where((r) => r.status == 'baru').toList();
    final riwayat = rp.items.where((r) => r.status != 'baru').toList();

    Widget daftar(List<ContentReport> data, String kosong) {
      if (data.isEmpty) {
        return EmptyView(icon: Icons.flag_outlined, message: kosong);
      }
      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: data.length,
        itemBuilder: (_, i) => _ReportCard(report: data[i]),
      );
    }

    Widget body;
    if (rp.isLoading) {
      body = const LoadingView();
    } else if (rp.errorMessage != null) {
      body = ErrorView(
        message: rp.errorMessage!,
        onRetry: () => context.read<ReportProvider>().listen(),
      );
    } else {
      body = TabBarView(children: [
        daftar(baru, 'Tidak ada laporan baru.'),
        daftar(riwayat, 'Belum ada riwayat laporan.'),
      ]);
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laporan Konten'),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.amber,
            tabs: [Tab(text: 'Baru (${baru.length})'), const Tab(text: 'Riwayat')],
          ),
        ),
        body: body,
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final ContentReport report;
  const _ReportCard({required this.report});

  Future<void> _lihat(BuildContext context) async {
    final q = await context.read<ReportProvider>().ambilSoal(report.questionId);
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Isi soal'),
        content: SingleChildScrollView(
          child: q == null
              ? const Text('Soal sudah tidak ada.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.pertanyaan,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (q.gambarBase64 != null && q.gambarBase64!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      QuestionImage(base64: q.gambarBase64!, maxHeight: 180),
                    ],
                    const SizedBox(height: 8),
                    for (var i = 0; i < q.opsi.length; i++)
                      Text(
                        '${String.fromCharCode(65 + i)}. ${q.opsi[i]}'
                        '${i == q.indexJawaban ? '  (jawaban)' : ''}',
                      ),
                    const SizedBox(height: 8),
                    Text('Pembahasan: ${q.pembahasan}'),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _hapus(BuildContext context) async {
    final ok = await konfirmasiHapus(
      context,
      judul: 'Hapus soal ini?',
      pesan: 'Soal dihapus permanen dan semua laporannya ditandai selesai.',
    );
    if (!ok || !context.mounted) return;
    final err = await context.read<ReportProvider>().hapusSoal(report);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(err ?? 'Soal dihapus')));
  }

  Future<void> _tolak(BuildContext context) async {
    final err = await context.read<ReportProvider>().tolak(report);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(err ?? 'Laporan ditolak')));
  }

  @override
  Widget build(BuildContext context) {
    final r = report;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(r.alasan,
                    style: const TextStyle(fontWeight: FontWeight.w800))),
                Text(_tgl(r.createdAt), style: const TextStyle(fontSize: 11)),
              ],
            ),
            const SizedBox(height: 8),
            Text(r.pertanyaan, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text('Kategori: ${r.categoryName}',
                style: const TextStyle(fontSize: 12)),
            if (r.detail.isNotEmpty)
              Text('Catatan pelapor: ${r.detail}',
                  style: const TextStyle(fontSize: 12)),
            Text('Dilaporkan oleh ${r.reporterName}',
                style: const TextStyle(fontSize: 12)),
            UploaderLine(
              uid: r.uploaderUid,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ProfileScreen(uid: r.uploaderUid)),
              ),
            ),
            const SizedBox(height: 8),
            if (r.status == 'baru')
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => _lihat(context),
                    child: const Text('Lihat soal'),
                  ),
                  OutlinedButton(
                    onPressed: () => _tolak(context),
                    child: const Text('Tolak'),
                  ),
                  FilledButton(
                    onPressed: () => _hapus(context),
                    child: const Text('Hapus soal'),
                  ),
                ],
              )
            else
              Text(
                'Status: ${r.status == 'selesai' ? 'selesai (soal dihapus)' : 'ditolak'}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
          ],
        ),
      ),
    );
  }
}