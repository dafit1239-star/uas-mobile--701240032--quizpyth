import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';

class UserAvatar extends StatefulWidget {
  final String uid;
  final double radius;
  const UserAvatar({super.key, required this.uid, this.radius = 20});

  @override
  State<UserAvatar> createState() => _UserAvatarState();
}

class _UserAvatarState extends State<UserAvatar> {
  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void didUpdateWidget(covariant UserAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) _muat();
  }

  void _muat() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileProvider>().ensure(widget.uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfileProvider>().of(widget.uid);
    final foto = p?.foto;
    final huruf =
        (p != null && p.nama.isNotEmpty) ? p.nama[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: AppColors.kuning,
      foregroundColor: AppColors.tinta,
      backgroundImage: foto != null ? MemoryImage(foto) : null,
      child: foto == null
          ? Text(huruf,
              style: TextStyle(
                  fontSize: widget.radius * 0.9, fontWeight: FontWeight.w800))
          : null,
    );
  }
}

/// Baris "Oleh (foto) nama". Bisa diketuk untuk membuka profil.
class UploaderLine extends StatelessWidget {
  final String uid;
  final VoidCallback? onTap;
  const UploaderLine({super.key, required this.uid, this.onTap});

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<ProfileProvider>().of(uid)?.nama ?? 'memuat...';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            UserAvatar(uid: uid, radius: 10),
            const SizedBox(width: 6),
            Flexible(
              child: Text('Oleh $nama',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}