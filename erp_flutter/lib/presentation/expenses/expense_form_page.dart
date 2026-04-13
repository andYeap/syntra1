import 'package:erp_flutter/data/models/expense.dart';
import 'package:erp_flutter/presentation/expenses/expense_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ExpenseFormPage extends StatefulWidget {
  const ExpenseFormPage({super.key, this.existing});

  final Expense? existing;

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _deskripsiCtrl;
  late final TextEditingController _jumlahCtrl;
  late DateTime _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _deskripsiCtrl = TextEditingController(text: e?.deskripsi ?? '');
    _jumlahCtrl = TextEditingController(
      text: e?.jumlah.toStringAsFixed(0) ?? '',
    );
    _selectedDate = e?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _deskripsiCtrl.dispose();
    _jumlahCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final expense = Expense(
      id: widget.existing?.id ?? 0,
      deskripsi: _deskripsiCtrl.text.trim(),
      jumlah: double.tryParse(_jumlahCtrl.text) ?? 0,
      tanggal: _selectedDate,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    final ctrl = context.read<ExpenseController>();
    final bool ok;
    if (widget.existing == null) {
      ok = await ctrl.createExpense(expense);
    } else {
      ok = await ctrl.updateExpense(widget.existing!.id, expense);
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
    final dateFmt = DateFormat('d MMMM yyyy', 'id');

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Pengeluaran' : 'Tambah Pengeluaran'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _deskripsiCtrl,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 2,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Deskripsi wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _jumlahCtrl,
                decoration: const InputDecoration(
                  labelText: 'Jumlah (Rp)',
                  prefixIcon: Icon(Icons.attach_money_outlined),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Jumlah wajib diisi';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0) return 'Masukkan angka positif';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(dateFmt.format(_selectedDate)),
                ),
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
                label: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Pengeluaran'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
