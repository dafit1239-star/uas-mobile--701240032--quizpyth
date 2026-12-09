import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../providers/auth_provider.dart';
import '../providers/question_provider.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../widgets/question_image.dart';

class QuestionFormScreen extends StatefulWidget {
  final Category category;
  final Question? question;

  const QuestionFormScreen({super.key, required this.category, this.question});

  @override
  State<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<QuestionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  String? _gambar;
  late final TextEditingController _pertanyaanC;
  late final TextEditingController _pembahasanC;
  late final List<TextEditingController> _opsiC;
  int _jawaban = 0;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final q = widget.question;
    _pertanyaanC = TextEditingController(text: q?.pertanyaan ?? '');
    _pembahasanC = TextEditingController(text: q?.pembahasan ?? '');
    _opsiC = List.generate(
      4,
      (i) => TextEditingController(
          text: (q != null && i < q.opsi.length) ? q.opsi[i] : ''),
    );
    _jawaban = q?.indexJawaban ?? 0;
    _gambar = q?.gambarBase64;
  }

  @override
  void dispose() {
    _pertanyaanC.dispose();
    _pembahasanC.dispose();
    for (final c in _opsiC) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validasiOpsi(int index, String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Opsi wajib diisi';
    for (var i = 0; i < _opsiC.length; i++) {
      if (i != index &&
          _opsiC[i].text.trim().toLowerCase() == s.toLowerCase()) {
        return 'Opsi tidak boleh sama';
      }
    }
    return null;
  }

  Future<void> _pilihGambar() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 60,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 400 * 1024) {
        setState(() => _error = 'Gambar terlalu besar (maks 400 KB). Pilih gambar lain.');
        return;
      }
      setState(() {
        _gambar = base64Encode(bytes);
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memuat gambar.');
    }
  }
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final uid = context.read<AuthProvider>().user!.uid;
    final provider = context.read<QuestionProvider>();
    final old = widget.question;
    final q = Question(
      id: old?.id ?? '',
      categoryId: widget.category.id,
      gambarBase64: _gambar,
      pertanyaan: _pertanyaanC.text.trim(),
      opsi: _opsiC.map((c) => c.text.trim()).toList(),
      indexJawaban: _jawaban,
      pembahasan: _pembahasanC.text.trim(),
      createdBy: old?.createdBy ?? uid,
      createdAt: old?.createdAt ?? DateTime.now(),
    );
    final err = old == null ? await provider.add(q) : await provider.update(q);
    if (!mounted) return;
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(old == null ? 'Soal ditambahkan' : 'Soal diperbarui')),
      );
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.question != null;
    return Scaffold(
      appBar: AppBar(title: Text(edit ? 'Ubah Soal' : 'Tambah Soal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _pertanyaanC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Pertanyaan',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Pertanyaan minimal 10 karakter'
                    : null,
              ),
                            if (_gambar != null) ...[
                QuestionImage(base64: _gambar!, maxHeight: 200),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _saving ? null : _pilihGambar,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(_gambar == null ? 'Tambah gambar' : 'Ganti gambar'),
                  ),
                  if (_gambar != null)
                    TextButton.icon(
                      onPressed: _saving ? null : () => setState(() => _gambar = null),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus gambar'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < 4; i++) ...[
                TextFormField(
                  controller: _opsiC[i],
                  decoration: InputDecoration(
                    labelText: 'Opsi ${String.fromCharCode(65 + i)}',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => _validasiOpsi(i, v),
                ),
                const SizedBox(height: 12),
              ],
              const Text('Jawaban benar'),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('A')),
                    ButtonSegment(value: 1, label: Text('B')),
                    ButtonSegment(value: 2, label: Text('C')),
                    ButtonSegment(value: 3, label: Text('D')),
                  ],
                  selected: {_jawaban},
                  onSelectionChanged: (s) =>
                      setState(() => _jawaban = s.first),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pembahasanC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Pembahasan',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Pembahasan minimal 5 karakter'
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}