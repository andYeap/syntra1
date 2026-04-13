import 'package:erp_flutter/data/models/expense.dart';
import 'package:erp_flutter/data/repositories/expense_repository.dart';
import 'package:flutter/foundation.dart';

class ExpenseController extends ChangeNotifier {
  ExpenseController(this._repository);

  final ExpenseRepository _repository;

  List<Expense> expenses = [];
  bool isLoading = false;
  String? error;

  Future<void> loadExpenses() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      expenses = await _repository.list();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createExpense(Expense expense) async {
    try {
      final created = await _repository.create(expense);
      expenses.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateExpense(int id, Expense expense) async {
    try {
      final updated = await _repository.update(id, expense);
      final idx = expenses.indexWhere((e) => e.id == id);
      if (idx >= 0) expenses[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExpense(int id) async {
    try {
      await _repository.delete(id);
      expenses.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Total pengeluaran bulan ini
  double get totalBulanIni {
    final now = DateTime.now();
    return expenses
        .where(
          (e) => e.tanggal.year == now.year && e.tanggal.month == now.month,
        )
        .fold(0.0, (sum, e) => sum + e.jumlah);
  }

  /// Total semua pengeluaran
  double get grandTotal => expenses.fold(0.0, (sum, e) => sum + e.jumlah);
}
