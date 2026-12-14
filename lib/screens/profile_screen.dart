import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/user_avatar.dart';

class ProfileScreen extends StatefulWidget {
  final String uid;
  const ProfileScreen({super.key, required this.uid});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _picker = ImagePicker();
  int? _jumlah;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  @override
  void dispose() {
    _namaC.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    final pp = context.read<ProfileProvider>();
    await pp.ensure(widget.uid);
    final n = await pp.countQuestions(widget.uid);
    if (!mounted) return;
    setState(() {
      _namaC.text = pp.of(widget.uid)?.nama ?? '';
      _jumlah = n;
    });
  }

  void _snack(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _simpanNama() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final nama = _namaC.text.trim();
    final pp = context.read<ProfileProvider>();
    final auth = context.read<AuthProvider>();
    final e1 = await pp.setName(widget.uid, nama);
    final e2 = e1 == null ? await auth.updateName(nama) : null;
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = e1 ?? e2;
    });
    if (_error == null) _snack('Nama diperbarui');
  }

  Future<void> _gantiFoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 150 * 1024) {
        _snack('Foto terlalu besar (maks 150 KB). Pilih foto lain.');
        return;
      }
      final err = await context
          .read<ProfileProvider>()
          .setPhoto(widget.uid, base64Encode(bytes));
      if (!mounted) return;
      _snack(err ?? 'Foto profil diperbarui');
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal memuat foto: $e');
    }
  }

  Future<void> _hapusFoto() async {
    final err = await context.read<ProfileProvider>().setPhoto(widget.uid, null);
    if (!mounted) return;
    _snack(err ?? 'Foto profil dihapus');
  }

  Future<void> _keluar() async {
    final auth = context.read<AuthProvider>();
    Navigator.of(context).popUntil((r) => r.isFirst);
    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final p = context.watch<ProfileProvider>().of(widget.uid);
    final milik = widget.uid == auth.user?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(milik ? 'Profil Saya' : 'Profil Pengunggah')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Stack(
              children: [
                UserAvatar(uid: widget.uid, radius: 56),
                if (milik)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.biru,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        tooltip: 'Ganti foto',
                        icon: const Icon(Icons.camera_alt,
                            size: 18, color: Colors.white),
                        onPressed: _gantiFoto,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (milik && p?.foto != null)
            Center(
              child: TextButton(
                onPressed: _hapusFoto,
                child: const Text('Hapus foto'),
              ),
            ),
          const SizedBox(height: 16),
          if (!milik)
            Center(
              child: Text(p?.nama ?? 'Memuat...',
                  style: Theme.of(context).textTheme.headlineSmall),
            ),
          if (milik)
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _namaC,
                    maxLength: 30,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Nama minimal 3 karakter'
                        : null,
                  ),
                  if (_error != null)
                    Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _simpanNama,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Simpan nama'),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                if (milik)
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email'),
                    subtitle: Text(auth.user?.email ?? '-'),
                  ),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Soal diunggah'),
                  trailing: Text(_jumlah?.toString() ?? '...',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
              ],
            ),
          ),
          if (milik) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _keluar,
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
            ),
          ],
        ],
      ),
    );
  }
}