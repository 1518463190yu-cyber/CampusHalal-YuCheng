import 'package:intl/intl.dart';

class FormatUtils {
  FormatUtils._();

  static final currency = NumberFormat.currency(
    locale: 'ms_MY',
    symbol: 'RM ',
    decimalDigits: 2,
  );

  /// Format currency to RM X.XX
  static String formatCurrency(double amount) {
    return currency.format(amount);
  }

  /// Format RM without trailing .00 if whole number
  static String formatPrice(double amount) {
    if (amount == amount.truncateToDouble()) {
      return 'RM ${amount.toStringAsFixed(0)}';
    }
    return 'RM ${amount.toStringAsFixed(2)}';
  }

  /// Format date: dd/MM/yyyy
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Format date time: dd/MM/yyyy HH:mm
  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  /// Format time: HH:mm
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  /// Generate order number: CH + yyyyMMdd + 4digits
  static String generateOrderNo() {
    final now = DateTime.now();
    final dateStr = DateFormat('yyyyMMdd').format(now);
    final rand = (now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    return 'CH$dateStr$rand';
  }

  /// Generate 4-digit pickup code
  static String generatePickupCode() {
    final letters = 'ABCDEFGHJKMNPQRSTUVWXYZ';
    final rand = DateTime.now().millisecondsSinceEpoch;
    final letter = letters[rand % letters.length];
    final digits = (rand % 1000).toString().padLeft(3, '0');
    return '$letter$digits';
  }

  /// Mask phone number: 012-***-1234
  static String maskPhone(String phone) {
    if (phone.length < 7) return phone;
    return '${phone.substring(0, 3)}-***-${phone.substring(phone.length - 4)}';
  }

  /// Countdown from minutes to mm:ss
  static String formatCountdown(Duration duration) {
    final min = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$min:$sec';
  }
}
