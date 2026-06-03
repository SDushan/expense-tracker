import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../summary/domain/category_summary.dart';
import '../domain/expense_category.dart';
import '../domain/expense_model.dart';

class MockExpenseService {
  MockExpenseService({SharedPreferences? prefs, Duration? latency})
    : _prefs = prefs,
      _latency = latency ?? const Duration(milliseconds: 400);

  static const _storageKey = 'mock_expenses_v1';

  final SharedPreferences? _prefs;
  final Duration _latency;
  final _uuid = const Uuid();
  List<Map<String, dynamic>>? _cache;

  Future<void> _delay() => Future<void>.delayed(_latency);

  Future<List<Map<String, dynamic>>> _loadAll() async {
    if (_cache != null) return _cache!;
    final prefs = _prefs;
    if (prefs != null) {
      final raw = prefs.getString(_storageKey);
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _cache = list.cast<Map<String, dynamic>>();
        return _cache!;
      }
    }
    _cache = _seedData();
    await _persist();
    return _cache!;
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null || _cache == null) return;
    await prefs.setString(_storageKey, jsonEncode(_cache));
  }

  List<Map<String, dynamic>> _seedData() {
    final now = DateTime.now().toUtc();
    return [
      {
        'id': _uuid.v4(),
        'amount': 12.50,
        'currency': 'USD',
        'category': ExpenseCategory.food.apiValue,
        'note': 'Lunch',
        'date': _toDateOnly(now.subtract(const Duration(days: 1))),
        'createdAt': now.subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': _uuid.v4(),
        'amount': 45.00,
        'currency': 'USD',
        'category': ExpenseCategory.transport.apiValue,
        'date': _toDateOnly(now.subtract(const Duration(days: 2))),
        'createdAt': now.subtract(const Duration(days: 2)).toIso8601String(),
      },
      {
        'id': _uuid.v4(),
        'amount': 28.99,
        'currency': 'USD',
        'category': ExpenseCategory.entertainment.apiValue,
        'note': 'Streaming',
        'date': _toDateOnly(now.subtract(const Duration(days: 3))),
        'createdAt': now.subtract(const Duration(days: 3)).toIso8601String(),
      },
      {
        'id': _uuid.v4(),
        'amount': 120.00,
        'currency': 'USD',
        'category': ExpenseCategory.bills.apiValue,
        'date': _toDateOnly(now.subtract(const Duration(days: 5))),
        'createdAt': now.subtract(const Duration(days: 5)).toIso8601String(),
      },
      {
        'id': _uuid.v4(),
        'amount': 35.75,
        'currency': 'USD',
        'category': ExpenseCategory.shopping.apiValue,
        'date': _toDateOnly(now.subtract(const Duration(days: 7))),
        'createdAt': now.subtract(const Duration(days: 7)).toIso8601String(),
      },
    ];
  }

  Future<List<Expense>> fetchExpenses() async {
    await _delay();
    final rows = await _loadAll();
    final expenses = rows.map(Expense.fromJson).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return expenses;
  }

  Future<Expense> fetchExpense(String id) async {
    await _delay();
    final rows = await _loadAll();
    final index = rows.indexWhere((r) => r['id'] == id);
    if (index < 0) throw MockApiException(404, 'Expense not found');
    return Expense.fromJson(rows[index]);
  }

  Future<Expense> createExpense(CreateExpenseInput input) async {
    await _delay();
    final rows = await _loadAll();
    final createdAt = DateTime.now().toUtc();
    final row = {
      'id': _uuid.v4(),
      ...input.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
    rows.add(row);
    await _persist();
    return Expense.fromJson(row);
  }

  Future<Expense> updateExpense(String id, CreateExpenseInput input) async {
    await _delay();
    final rows = await _loadAll();
    final index = rows.indexWhere((r) => r['id'] == id);
    if (index < 0) throw MockApiException(404, 'Expense not found');
    final existing = rows[index];
    final updated = {
      'id': id,
      ...input.toJson(),
      'createdAt': existing['createdAt'],
    };
    rows[index] = updated;
    await _persist();
    return Expense.fromJson(updated);
  }

  Future<void> deleteExpense(String id) async {
    await _delay();
    final rows = await _loadAll();
    final before = rows.length;
    rows.removeWhere((r) => r['id'] == id);
    if (rows.length == before) throw MockApiException(404, 'Expense not found');
    await _persist();
  }

  Future<List<CategorySummary>> fetchCategorySummaries() async {
    await _delay();
    final rows = await _loadAll();
    final expenses = rows.map(Expense.fromJson).toList();
    if (expenses.isEmpty) return [];

    final grandTotal = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final byCategory = <ExpenseCategory, List<Expense>>{};
    for (final e in expenses) {
      byCategory.putIfAbsent(e.category, () => []).add(e);
    }

    return byCategory.entries.map((entry) {
      final items = entry.value;
      final total = items.fold<double>(0, (s, e) => s + e.amount);
      return CategorySummary(
        category: entry.key,
        total: total,
        count: items.length,
        percentage: grandTotal == 0 ? 0 : (total / grandTotal) * 100,
      );
    }).toList()..sort((a, b) => b.total.compareTo(a.total));
  }
}

class MockApiException implements Exception {
  MockApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'MockApiException($statusCode): $message';
}

String _toDateOnly(DateTime d) {
  return DateTime(d.year, d.month, d.day).toIso8601String().split('T').first;
}
