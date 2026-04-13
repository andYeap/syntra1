class Product {
  const Product({
    required this.id,
    required this.namaBarang,
    required this.kode,
    required this.stok,
    required this.kategori,
    required this.golongan,
    required this.hargaBeli,
    required this.hargaJual,
    required this.createdAt,
  });

  final int id;
  final String namaBarang;
  final String kode;
  final int stok;
  final String kategori;
  final String golongan;
  final double hargaBeli;
  final double hargaJual;
  final DateTime createdAt;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['ID'] as num?)?.toInt() ?? 0,
      namaBarang: json['NamaBarang'] as String? ?? '',
      kode: json['Kode'] as String? ?? '',
      stok: (json['Stok'] as num?)?.toInt() ?? 0,
      kategori: json['Kategori'] as String? ?? '',
      golongan: json['Golongan'] as String? ?? '',
      hargaBeli: (json['HargaBeli'] as num?)?.toDouble() ?? 0.0,
      hargaJual: (json['HargaJual'] as num?)?.toDouble() ?? 0.0,
      createdAt:
          DateTime.tryParse(json['CreatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toRequestJson() => {
    'nama_barang': namaBarang,
    'kode': kode,
    'stok': stok,
    'kategori': kategori,
    'golongan': golongan,
    'harga_beli': hargaBeli,
    'harga_jual': hargaJual,
  };
}
