class Expense {
  const Expense({
    required this.id,
    required this.deskripsi,
    required this.jumlah,
    required this.tanggal,
    required this.createdAt,
  });

  final int id;
  final String deskripsi;
  final double jumlah;
  final DateTime tanggal;
  final DateTime createdAt;

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: (json['ID'] as num?)?.toInt() ?? 0,
      deskripsi: json['Deskripsi'] as String? ?? '',
      jumlah: (json['Jumlah'] as num?)?.toDouble() ?? 0.0,
      tanggal:
          DateTime.tryParse(json['Tanggal'] as String? ?? '') ?? DateTime.now(),
      createdAt:
          DateTime.tryParse(json['CreatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toRequestJson() => {
    'deskripsi': deskripsi,
    'jumlah': jumlah,
    'tanggal':
        '${tanggal.year.toString().padLeft(4, '0')}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}',
  };
}
