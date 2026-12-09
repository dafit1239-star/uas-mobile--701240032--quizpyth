enum _Mode { tanya, opsi, bahas }

class ParsedQuestion {
  final String pertanyaan;
  final List<String> opsi;
  final int indexJawaban;
  final String pembahasan;

  const ParsedQuestion({
    required this.pertanyaan,
    required this.opsi,
    required this.indexJawaban,
    required this.pembahasan,
  });
}

class ParseResult {
  final List<ParsedQuestion> soal;
  final List<String> galat;
  const ParseResult(this.soal, this.galat);
}

class QuestionParser {
  static final RegExp _opsiRe = RegExp(r'^([A-Da-d])[.)]\s+(.+)$');
  static final RegExp _jawabRe = RegExp(
    r'^jawaban\s*:?\s*([A-Da-d])\b[.)]?\s*(.*)$',
    caseSensitive: false,
  );
  static final RegExp _bahasRe =
      RegExp(r'^pembahasan\s*:\s*(.*)$', caseSensitive: false);
  static final RegExp _nomorRe = RegExp(r'^\d+[.)]\s*');
  static final RegExp _hiasanRe = RegExp(r'^(#+\s*|-\s+)');

  static String _bersihkan(String s) =>
      s.replaceAll('*', '').trim().replaceFirst(_hiasanRe, '').trim();

  static ParseResult parse(String teks) {
    final soal = <ParsedQuestion>[];
    final galat = <String>[];
    final blok = teks.replaceAll('\r\n', '\n').split(RegExp(r'\n\s*\n'));
    var no = 0;

    for (final b in blok) {
      final baris = b
          .split('\n')
          .map(_bersihkan)
          .where((l) => l.isNotEmpty)
          .toList();
      if (baris.isEmpty) continue;
      no++;
      final pesan = _satuBlok(baris, soal);
      if (pesan != null) {
        final awal = baris.first.length > 40
            ? '${baris.first.substring(0, 40)}...'
            : baris.first;
        galat.add('Blok $no ("$awal"): $pesan');
      }
    }
    return ParseResult(soal, galat);
  }

  /// Mengembalikan null jika sukses, atau pesan galat.
  static String? _satuBlok(List<String> baris, List<ParsedQuestion> hasil) {
    final tanya = <String>[];
    final opsi = <int, String>{};
    final bahas = <String>[];
    int? jawab;
    int? terakhir;
    var mode = _Mode.tanya;

    for (final l in baris) {
      final mJ = _jawabRe.firstMatch(l);
      if (mJ != null) {
        jawab = mJ.group(1)!.toUpperCase().codeUnitAt(0) - 65;
        final mB = _bahasRe.firstMatch((mJ.group(2) ?? '').trim());
        if (mB != null) bahas.add(mB.group(1)!.trim());
        mode = _Mode.bahas;
        continue;
      }
      final mP = _bahasRe.firstMatch(l);
      if (mP != null) {
        bahas.add(mP.group(1)!.trim());
        mode = _Mode.bahas;
        continue;
      }
      final mO = _opsiRe.firstMatch(l);
      if (mO != null && mode != _Mode.bahas) {
        final idx = mO.group(1)!.toUpperCase().codeUnitAt(0) - 65;
        opsi[idx] = mO.group(2)!.trim();
        terakhir = idx;
        mode = _Mode.opsi;
        continue;
      }
      switch (mode) {
        case _Mode.tanya:
          tanya.add(l);
        case _Mode.opsi:
          if (terakhir != null) opsi[terakhir] = '${opsi[terakhir]} $l';
        case _Mode.bahas:
          bahas.add(l);
      }
    }

    final pertanyaan = tanya.join(' ').replaceFirst(_nomorRe, '').trim();
    if (pertanyaan.length < 10) return 'pertanyaan minimal 10 karakter';
    if (opsi.length != 4) return 'harus ada tepat 4 opsi (A, B, C, D)';
    final daftar = [for (var i = 0; i < 4; i++) opsi[i]!];
    if (daftar.map((e) => e.toLowerCase()).toSet().length != 4) {
      return 'opsi tidak boleh sama';
    }
    if (jawab == null) return 'baris "Jawaban: A/B/C/D" tidak ditemukan';
    final pembahasan = bahas.where((e) => e.isNotEmpty).join(' ').trim();
    if (pembahasan.length < 5) return 'pembahasan minimal 5 karakter';

    hasil.add(ParsedQuestion(
      pertanyaan: pertanyaan,
      opsi: daftar,
      indexJawaban: jawab,
      pembahasan: pembahasan,
    ));
    return null;
  }
}