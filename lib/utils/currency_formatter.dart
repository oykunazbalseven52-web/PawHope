class CurrencyFormatter {
  CurrencyFormatter._();
  static String formatMinor(int minor) {
    final absolute = minor.abs();
    final whole = (absolute ~/ 100).toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    final fraction = absolute % 100;
    return '${minor < 0 ? '-' : ''}₺$whole${fraction == 0 ? '' : ',${fraction.toString().padLeft(2, '0')}'}';
  }

  static String formatAmount(double amount, String unit) {
    final text = amount == amount.truncateToDouble()
        ? amount.toInt().toString()
        : amount.toString();
    return '$text $unit';
  }
}
