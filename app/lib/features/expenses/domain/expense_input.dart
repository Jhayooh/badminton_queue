int? parseExpenseCentavos(String input) {
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(input.trim());
  if (match == null) return null;
  final fraction = (match[2] ?? '').padRight(2, '0');
  return int.tryParse('${match[1]}$fraction', radix: 10);
}

int? parseShuttleQuantity(String input) {
  final digits = input.trim();
  if (!RegExp(r'^\d+$').hasMatch(digits)) return null;
  return int.tryParse(digits, radix: 10);
}

int? parseBillingCount(String input) {
  final count = parseShuttleQuantity(input);
  return count != null && count > 0 ? count : null;
}

String formatExpenseInput(int centavos) =>
    '${centavos ~/ 100}.${(centavos % 100).toString().padLeft(2, '0')}';
