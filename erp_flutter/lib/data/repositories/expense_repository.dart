import 'package:erp_flutter/data/models/expense.dart';
import 'package:erp_flutter/data/services/api_client.dart';

class ExpenseRepository {
  ExpenseRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  Future<List<Expense>> list() async {
    final data = await _api.get('/expenses') as List<dynamic>;
    return data.cast<Map<String, dynamic>>().map(Expense.fromJson).toList();
  }

  Future<Expense> create(Expense expense) async {
    final data =
        await _api.post('/expenses', body: expense.toRequestJson())
            as Map<String, dynamic>;
    return Expense.fromJson(data);
  }

  Future<Expense> update(int id, Expense expense) async {
    final data =
        await _api.put('/expenses/$id', body: expense.toRequestJson())
            as Map<String, dynamic>;
    return Expense.fromJson(data);
  }

  Future<void> delete(int id) async {
    await _api.delete('/expenses/$id');
  }
}
