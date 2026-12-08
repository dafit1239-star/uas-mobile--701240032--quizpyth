import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/state_views.dart';
import 'question_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CategoryProvider>().listen();
    });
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cat = context.watch<CategoryProvider>();
    final uid = auth.user?.uid;

    Widget body;
    if (cat.isLoading) {
      body = const LoadingView();
    } else if (cat.errorMessage != null) {
      body = ErrorView(
        message: cat.errorMessage!,
        onRetry: () => context.read<CategoryProvider>().listen(),
      );
    } else if (cat.items.isEmpty) {
      body = const EmptyView(
        icon: Icons.category_outlined,
        message: 'Belum ada kategori.\nKetuk tombol + untuk menambah.',
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: cat.items.length,
        itemBuilder: (_, i) {
          final c = cat.items[i];
          final milikSaya = c.createdBy == uid;
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.folder)),
              title: Text(c.nama),
              subtitle: Text(c.deskripsi,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: milikSaya
                  ? PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'ubah') {
                          showCategoryFormDialog(context, category: c);
                        } else {
                          _hapus(c);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                        PopupMenuItem(value: 'hapus', child: Text('Hapus')),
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
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, ${auth.displayName}'),
        actions: [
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