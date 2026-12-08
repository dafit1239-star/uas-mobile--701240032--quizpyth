import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';

Future<void> showCategoryFormDialog(BuildContext context,
    {Category? category}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => CategoryFormDialog(category: category),
  );
}

class CategoryFormDialog extends StatefulWidget {
  final Category? category;
  const CategoryFormDialog({super.key, this.category});

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaC;
  late final TextEditingController _deskC;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _namaC = TextEditingController(text: widget.category?.nama ?? '');
    _deskC = TextEditingController(text: widget.category?.deskripsi ?? '');
  }

  @override
  void dispose() {
    _namaC.dispose();
    _deskC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final uid = context.read<AuthProvider>().user!.uid;
    final provider = context.read<CategoryProvider>();
    final old = widget.category;
    final c = Category(
      id: old?.id ?? '',
      nama: _namaC.text.trim(),
      deskripsi: _deskC.text.trim(),
      createdBy: old?.createdBy ?? uid,
    );
    final err = old == null ? await provider.add(c) : await provider.update(c);
    if (!mounted) return;
    if (err == null) {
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
    final edit = widget.category != null;
    return AlertDialog(
      title: Text(edit ? 'Ubah Kategori' : 'Tambah Kategori'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _namaC,
                decoration: const InputDecoration(
                  labelText: 'Nama kategori',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 3)
                    ? 'Minimal 3 karakter'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deskC,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Deskripsi wajib diisi'
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}