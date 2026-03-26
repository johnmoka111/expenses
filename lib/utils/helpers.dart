import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';

// ─── Currency Formatting ─────────────────────────────────────────────────────
String formatAmount(double amount, String currencySymbol) {
  final formatter = NumberFormat('#,##0.00', 'fr_FR');
  return '${formatter.format(amount)} $currencySymbol';
}

String formatAmountCompact(double amount, String currencySymbol) {
  if (amount >= 1000000) {
    return '${(amount / 1000000).toStringAsFixed(1)}M $currencySymbol';
  } else if (amount >= 1000) {
    return '${(amount / 1000).toStringAsFixed(1)}k $currencySymbol';
  }
  return '${amount.toStringAsFixed(0)} $currencySymbol';
}

// ─── Date Formatting ──────────────────────────────────────────────────────────
String formatDate(DateTime date) {
  return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
}

String formatDateLong(DateTime date) {
  return DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(date);
}

String formatDateShort(DateTime date) {
  return DateFormat('dd MMM', 'fr_FR').format(date);
}

String formatMonthYear(DateTime date) {
  return DateFormat('MMMM yyyy', 'fr_FR').format(date);
}

String formatTime(DateTime date) {
  return DateFormat('HH:mm', 'fr_FR').format(date);
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

bool isSameMonth(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month;
}

String getRelativeDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(date.year, date.month, date.day);
  final diff = today.difference(dateOnly).inDays;

  if (diff == 0) return "Aujourd'hui";
  if (diff == 1) return 'Hier';
  if (diff <= 7) return 'Il y a $diff jours';
  return formatDate(date);
}

// ─── Color Helpers ────────────────────────────────────────────────────────────
Color colorFromHex(int hex) => Color(hex);

Color lightenColor(Color color, [double amount = .2]) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}

Color darkenColor(Color color, [double amount = .2]) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}

// ─── Icon Helpers ─────────────────────────────────────────────────────────────
IconData iconFromCodePoint(int codePoint) => IconData(
      codePoint,
      fontFamily: 'MaterialIcons',
    );

// ─── Percentage ───────────────────────────────────────────────────────────────
double calculatePercentage(double value, double total) {
  if (total == 0) return 0;
  return (value / total * 100).clamp(0, 100);
}

String formatPercentage(double value, double total) {
  final p = calculatePercentage(value, total);
  return '${p.toStringAsFixed(1)}%';
}

// ─── Budget Status ────────────────────────────────────────────────────────────
Color getBudgetStatusColor(double spent, double budget) {
  if (budget == 0) return Colors.grey;
  final ratio = spent / budget;
  if (ratio >= 1.0) return Colors.red;
  if (ratio >= 0.8) return Colors.orange;
  return const Color(0xFF43E97B);
}

// ─── Month Range ─────────────────────────────────────────────────────────────
DateTime startOfMonth(DateTime date) => DateTime(date.year, date.month, 1);
DateTime endOfMonth(DateTime date) => DateTime(date.year, date.month + 1, 0, 23, 59, 59);

// ─── Day Name ─────────────────────────────────────────────────────────────────
String getDayName(int weekday) {
  const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  return days[(weekday - 1) % 7];
}

// ─── Month Name ───────────────────────────────────────────────────────────────
String getMonthName(int month) => kMonths[month - 1];

// ─── CSV Export ───────────────────────────────────────────────────────────────
String buildCsvContent(List<Map<String, dynamic>> data) {
  final sb = StringBuffer();
  sb.writeln('Date,Montant,Catégorie,Description,Mode de paiement');
  for (final row in data) {
    sb.writeln(
      '${row['date']},${row['amount']},${row['category']},${row['description']},${row['payment']}',
    );
  }
  return sb.toString();
}

// ─── Snackbar helper ─────────────────────────────────────────────────────────
void showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? const Color(0xFFFF6584) : const Color(0xFF43E97B),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
