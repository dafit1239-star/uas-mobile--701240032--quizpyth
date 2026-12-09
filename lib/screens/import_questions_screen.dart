import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../providers/auth_provider.dart';
import '../providers/question_provider.dart';
import '../utils/question_parser.dart';

const String _contoh = '''Apa kepanjangan dari SQL?
A. Structured Query Language
B. Simple Question Logic
C. System Quality Level
D. Standard Queue List
Jawaban: A
Pembahasan: SQL adalah bahasa standar untuk mengelola basis data relasional.

Perintah SQL untuk mengambil data dari tabel adalah...
A. INSERT
B. SELECT
C. UPDATE
D. CREATE
Jawaban: B
Pembahasan: SELECT dipakai untuk membaca atau menampilkan data.''';

class ImportQuestionsScreen extends StatefulWidget {
  final Category category;
  const ImportQuestionsScreen({super.key, required this.category});

  @override
  State<ImportQuestionsScreen> createState() => _ImportQuestionsScreenState();
}

class _ImportQuestionsScreenState extends State<ImportQuestionsScreen> {
  final _c = TextEditingController();
  ParseResult _hasil = const ParseResult([], []);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _periksa() {
    setState(() => _hasil = QuestionParser.parse(_c.text));
  }

  Future<void> _tempel() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    _c.text = data?.text ?? '';
    _periksa();
  }

  Future<void> _simpan() async {
    if (_hasil.soal.isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final uid = context.read<AuthProvider>().user!.uid;
    final provider = context.read<QuestionProvider>();
    final dasar = DateTime.now();
    final daftar = <Question>[
      for (var i = 0; i < _hasil.soal.length; i++)
        Question(
          id: '',
          categoryId: widget.category.id,
          pertanyaan: _hasil.soal[i].pertanyaan,
          opsi: _hasil.soal[i].opsi,
          indexJawaban: _hasil.soal[i].indexJawaban,
          pembahasan: _hasil.soal[i].pembahasan,
          createdBy: uid,
          // selisih 1 ms agar urutan soal tetap sesuai teks
          createdAt: dasar.add(Duration(milliseconds: i)),
        ),
    ];
    final err = await provider.addMany(daftar);
    if (!mounted) return;
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${daftar.length} soal ditambahkan')),
      );
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = err;
      });
    }
  }

  Widget _kartu(int i) {
    final s = _hasil.soal[i];
    final huruf = String.fromCharCode(65 + s.indexJawaban);
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${i + 1}')),
        title: Text(s.pertanyaan, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('Jawaban: $huruf. ${s.opsi[s.indexJawaban]}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final err = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: Text('Impor Soal: ${widget.category.nama}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Tempel banyak soal sekaligus. Pisahkan tiap soal dengan satu baris kosong.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _c,
            minLines: 10,
            maxLines: 18,
            onChanged: (_) => _periksa(),
            decoration: const InputDecoration(
              hintText: 'Tempel soal di sini...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _saving ? null : _tempel,
                icon: const Icon(Icons.content_paste),
                label: const Text('Tempel'),
              ),
              OutlinedButton.icon(
                onPressed: _saving
                    ? null
                    : () {
                        _c.text = _contoh;
                        _periksa();
                      },
                icon: const Icon(Icons.description_outlined),
                label: const Text('Contoh'),
              ),
              TextButton.icon(
                onPressed: _saving
                    ? null
                    : () {
                        _c.clear();
                        _periksa();
                      },
                icon: const Icon(Icons.clear),
                label: const Text('Kosongkan'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_c.text.trim().isNotEmpty)
            Text(
              '${_hasil.soal.length} soal valid · ${_hasil.galat.length} dilewati',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          for (final g in _hasil.galat)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('• $g', style: TextStyle(color: err)),
            ),
          const SizedBox(height: 8),
          for (var i = 0; i < _hasil.soal.length; i++) _kartu(i),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: TextStyle(color: err)),
            ),
        ],
      ),
      bottomNavigationBar: _hasil.soal.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: _saving ? null : _simpan,
                  icon: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload),
                  label: Text('Simpan ${_hasil.soal.length} soal'),
                ),
              ),
            ),
    );
  }
}