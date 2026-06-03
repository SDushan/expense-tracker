import 'package:intl/intl.dart';

final _currencyFormat = NumberFormat.currency(symbol: '\$');
final _dateFormat = DateFormat.yMMMd();
final _percentFormat = NumberFormat.decimalPercentPattern(decimalDigits: 1);

String formatAmount(double amount, {String? currency}) {
  if (currency != null && currency != 'USD') {
    return '$currency ${amount.toStringAsFixed(2)}';
  }
  return _currencyFormat.format(amount);
}

String formatDate(DateTime date) => _dateFormat.format(date);

String formatPercentage(double percentage) =>
    _percentFormat.format(percentage / 100);
