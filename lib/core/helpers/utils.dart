import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

int countPresent(List details) =>
    details.where((e) => e['status'] == 'present').length;

int countAbsent(List details) =>
    details.where((e) => e['status'] == 'absent').length;

String formatDateString(String iso) {
  final date = DateTime.parse(iso);
  return "${date.day} ${monthName(date.month)} ${date.year}";
}

String formatDateTime(DateTime? d) =>
    d == null ? 'Pilih Tanggal' : DateFormat('dd MMM yyyy', 'id_ID').format(d);

final formatterJson = DateFormat('yyyy-MM-dd');

String monthName(int m) {
  const months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "Mei",
    "Jun",
    "Jul",
    "Agu",
    "Sep",
    "Okt",
    "Nov",
    "Des",
  ];
  return months[m - 1];
}

String formatPrice(num value) {
  if (value % 1 == 0) {
    final str = value.toInt().toString();
    return str.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');
  } else {
    final fixed = value.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');
    final decPart = parts.length > 1 ? parts[1] : '';
    return decPart.isEmpty ? intPart : '$intPart,$decPart';
  }
}

/// Formats unit per animal like detail pages: up to 2 decimals, no `.0` if whole.
String formatUnitPerAnimal(num totalQty, int animalCount) {
  final double unitPerAnimal = animalCount > 0 ? totalQty / animalCount : 0.0;
  return unitPerAnimal.toStringAsFixed(
    unitPerAnimal.truncateToDouble() == unitPerAnimal ? 0 : 2,
  );
}

bool equalsIgnoreCase(String? string1, String? string2) {
  return string1?.toLowerCase() == string2?.toLowerCase();
}

extension StringDateFormatting on String {
  String toIndonesianDate() {
    try {
      final date = DateTime.parse(this);
      return DateFormat('d MMM yyyy', 'id').format(date);
    } catch (_) {
      return this;
    }
  }
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '0',
        selection: TextSelection.collapsed(offset: 1),
      );
    }

    // Remove leading zeros
    final number = int.parse(digitsOnly);
    final formatted = formatPrice(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

int parseToInt(dynamic value) {
  if (value == null) return 0;

  if (value is int) return value;

  if (value is double) return value.toInt();

  if (value is String) {
    final parsedDouble = double.tryParse(value);
    return parsedDouble?.toInt() ?? 0;
  }

  return 0;
}
