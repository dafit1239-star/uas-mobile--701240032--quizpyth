import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/content_report.dart';
import '../models/question.dart';
import '../providers/auth_provider.dart';
import '../providers/report_provider.dart';

const List<String> alasanLapor = [
  'Jawaban atau pembahasan salah',
  'Konten tidak pantas',
  'Gambar tidak pantas',
  'Soal ganda atau spam',
  'Lainnya',
];

Future<void> showReportDialog(
  BuildContext context, {
  required Question question,
  required String categoryName,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ReportDialog(question: question, categoryName: categoryName),
  );
  if (ok == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan terkirim. Terima kasih!')),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  final Question question;
  final String categoryName;
  const _ReportDialog({required this.question, required this.categoryName});

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _formKey = GlobalKey<FormState>();
  final _detailC = TextEditingController();
  int _alasan = 0;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _detailC.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    final rp = context.read<ReportProvider>();
    final q = widget.question;
    final r = ContentReport(
      id: '',
      questionId: q.id,
      categoryId: q.categoryId,
      categoryName: widget.categoryName,
      pertanyaan:
          q.pertanyaan.length > 200 ? q.pertanyaan.substring(0, 200) : q.pertanyaan,
      uploaderUid: q.createdBy,
      reportedBy: auth.user!.uid,
      reporterName: auth.displayName,
      alasan: alasanLapor[_alasan],
      detail: _detailC.text.trim(),
      status: 'baru',
      createdAt: DateTime.now(),
    );
    final err = await rp.kirim(r);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _saving = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Laporkan soal'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pilih alasan:'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (var i = 0; i < alasanLapor.length; i++)
                    ChoiceChip(
                      label: Text(alasanLapor[i]),
                      selected: _alasan == i,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() => _alasan = i),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _detailC,
                maxLines: 3,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Keterangan tambahan',
                ),
                validator: (v) {
                  final lainnya = _alasan == alasanLapor.length - 1;
                  if (lainnya && (v == null || v.trim().length < 5)) {
                    return 'Jelaskan alasannya (minimal 5 karakter)';
                  }
                  return null;
                },
              ),
              if (_error != null)
                Text(_error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _kirim,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Kirim'),
        ),
      ],
    );
  }
}