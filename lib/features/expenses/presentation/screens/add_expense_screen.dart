import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/utils/app_snackbar.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../domain/expense_category.dart';
import '../../domain/expense_model.dart';
import '../providers/expense_list_provider.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key, this.expenseId});

  final String? expenseId;

  bool get isEditing => expenseId != null;

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  static const _defaultCurrency = 'USD';
  static const _maxAmount = 999999.99;

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String _currency = _defaultCurrency;
  ExpenseCategory _category = ExpenseCategory.food;
  DateTime _date = DateTime.now();
  bool _initialized = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  CreateExpenseInput _buildInput() {
    return CreateExpenseInput(
      amount: double.parse(_amountController.text.trim()),
      currency: _currency,
      category: _category,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      date: _date,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final actions = ref.read(expenseActionsProvider.notifier);
    final ok = widget.isEditing
        ? await actions.updateExpense(widget.expenseId!, _buildInput())
        : await actions.create(_buildInput());

    if (!mounted) return;
    if (!ok) {
      final err = ref.read(expenseActionsProvider).error;
      AppSnackbar.error(context, err?.toString() ?? 'Something went wrong');
      return;
    }
    AppSnackbar.success(
      context,
      widget.isEditing ? 'Expense updated' : 'Expense added',
    );
    context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text('Are you sure you want to delete?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final ok = await ref
        .read(expenseActionsProvider.notifier)
        .remove(widget.expenseId!);
    if (!mounted) return;
    if (!ok) {
      AppSnackbar.error(context, 'Could not delete expense');
      return;
    }
    AppSnackbar.success(context, 'Expense deleted');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditing) {
      final detailAsync = ref.watch(expenseDetailProvider(widget.expenseId!));
      return detailAsync.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(
          appBar: AppBar(title: const Text('Edit expense')),
          body: ErrorStateWidget(message: e.toString()),
        ),
        data: (expense) {
          if (!_initialized) {
            _amountController.text = _formatAmountForField(expense.amount);
            _currency = expense.currency;
            _noteController.text = expense.note ?? '';
            _category = expense.category;
            _date = expense.date;
            _initialized = true;
          }
          return _buildForm(context);
        },
      );
    }
    return _buildForm(context);
  }

  Widget _buildForm(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit expense' : 'Add expense'),
        actions: [
          if (widget.isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: const [_AmountInputFormatter()],
              validator: _validateAmount,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExpenseCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in ExpenseCategory.values)
                  DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(_date.toLocal().toString().split(' ').first),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: Text(widget.isEditing ? 'Save' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }

  String? _validateAmount(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Amount is required';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter a valid number (max 2 decimal places)';
    }
    final parsed = double.tryParse(text);
    if (parsed == null || parsed <= 0) {
      return 'Amount must be greater than 0';
    }
    if (parsed > _maxAmount) {
      return 'Amount cannot exceed ${_maxAmount.toStringAsFixed(2)}';
    }
    return null;
  }

  String _formatAmountForField(double amount) {
    if (amount == amount.truncateToDouble()) {
      return amount.truncate().toString();
    }
    return amount.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
  }
}

/// Allows digits and a single decimal point (max 2 fractional digits).
class _AmountInputFormatter extends TextInputFormatter {
  const _AmountInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (!RegExp(r'^\d*\.?\d{0,2}$').hasMatch(text)) return oldValue;
    if (text.contains('.')) {
      final parts = text.split('.');
      if (parts.length > 2) return oldValue;
    }
    final parsed = double.tryParse(text);
    if (parsed != null && parsed > _AddExpenseScreenState._maxAmount) {
      return oldValue;
    }
    return newValue;
  }
}
