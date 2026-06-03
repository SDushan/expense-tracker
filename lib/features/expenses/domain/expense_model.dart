import 'package:equatable/equatable.dart';

import 'expense_category.dart';

/// Expense resource matching the API contract.
class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    required this.createdAt,
    this.note,
  });

  final String id;
  final double amount;
  final String currency;
  final ExpenseCategory category;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      category: ExpenseCategory.fromApi(json['category'] as String),
      note: json['note'] as String?,
      date: DateTime.parse(json['date'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'currency': currency,
    'category': category.apiValue,
    if (note != null) 'note': note,
    'date': _toDateOnly(date),
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  Expense copyWith({
    String? id,
    double? amount,
    String? currency,
    ExpenseCategory? category,
    String? note,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    amount,
    currency,
    category,
    note,
    date,
    createdAt,
  ];
}

/// Body for creating an expense.
class CreateExpenseInput extends Equatable {
  const CreateExpenseInput({
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    this.note,
  });

  final double amount;
  final String currency;
  final ExpenseCategory category;
  final String? note;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'currency': currency,
    'category': category.apiValue,
    if (note != null && note!.isNotEmpty) 'note': note,
    'date': _toDateOnly(date),
  };

  @override
  List<Object?> get props => [amount, currency, category, note, date];
}

String _toDateOnly(DateTime d) {
  final local = DateTime(d.year, d.month, d.day);
  return local.toIso8601String().split('T').first;
}
