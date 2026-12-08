class Category {
  final String id;
  final String nama;
  final String deskripsi;
  final String createdBy;

  const Category({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.createdBy,
  });

  factory Category.fromMap(Map<String, dynamic> map, String id) {
    return Category(
      id: id,
      nama: map['nama'] ?? '',
      deskripsi: map['deskripsi'] ?? '',
      createdBy: map['createdBy'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'deskripsi': deskripsi,
        'createdBy': createdBy,
      };
}