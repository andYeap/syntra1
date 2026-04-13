import 'package:erp_flutter/data/models/product.dart';
import 'package:erp_flutter/presentation/products/product_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.existing});

  final Product? existing;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _kodeCtrl;
  late final TextEditingController _stokCtrl;
  late final TextEditingController _kategoriCtrl;
  late final TextEditingController _golonganCtrl;
  late final TextEditingController _hargaBeliCtrl;
  late final TextEditingController _hargaJualCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _namaCtrl = TextEditingController(text: p?.namaBarang ?? '');
    _kodeCtrl = TextEditingController(text: p?.kode ?? '');
    _stokCtrl = TextEditingController(text: p?.stok.toString() ?? '0');
    _kategoriCtrl = TextEditingController(text: p?.kategori ?? '');
    _golonganCtrl = TextEditingController(text: p?.golongan ?? '');
    _hargaBeliCtrl = TextEditingController(
      text: p?.hargaBeli.toStringAsFixed(0) ?? '0',
    );
    _hargaJualCtrl = TextEditingController(
      text: p?.hargaJual.toStringAsFixed(0) ?? '0',
    );
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _kodeCtrl.dispose();
    _stokCtrl.dispose();
    _kategoriCtrl.dispose();
    _golonganCtrl.dispose();
    _hargaBeliCtrl.dispose();
    _hargaJualCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final product = Product(
      id: widget.existing?.id ?? 0,
      namaBarang: _namaCtrl.text.trim(),
      kode: _kodeCtrl.text.trim(),
      stok: int.tryParse(_stokCtrl.text) ?? 0,
      kategori: _kategoriCtrl.text.trim(),
      golongan: _golonganCtrl.text.trim(),
      hargaBeli: double.tryParse(_hargaBeliCtrl.text) ?? 0,
      hargaJual: double.tryParse(_hargaJualCtrl.text) ?? 0,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    final ctrl = context.read<ProductController>();
    final bool ok;
    if (widget.existing == null) {
      ok = await ctrl.createProduct(product);
    } else {
      ok = await ctrl.updateProduct(widget.existing!.id, product);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ctrl.error ?? 'Gagal menyimpan')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(
                controller: _namaCtrl,
                label: 'Nama Barang',
                icon: Icons.label_outline,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Nama barang wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              _field(
                controller: _kodeCtrl,
                label: 'Kode Barang',
                icon: Icons.qr_code,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Kode wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _stokCtrl,
                      label: 'Stok',
                      icon: Icons.layers_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _kategoriCtrl,
                      label: 'Kategori',
                      icon: Icons.category_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(
                controller: _golonganCtrl,
                label: 'Golongan',
                icon: Icons.folder_outlined,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _hargaBeliCtrl,
                      label: 'Harga Beli (Rp)',
                      icon: Icons.shopping_cart_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: false,
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: _hargaJualCtrl,
                      label: 'Harga Jual (Rp)',
                      icon: Icons.sell_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: false,
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isLoading ? null : _submit,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(isEdit ? Icons.save_outlined : Icons.add),
                label: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: validator,
    );
  }
}
