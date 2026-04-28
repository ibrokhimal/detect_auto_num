/// O'zbekiston avtomobil raqamlarini tekshirish uchun yordamchi class.
///
/// Qo'llab-quvvatlanadigan formatlar:
///   - Yangi format:   01 A 123 BC    (region 2 raqam + harf + 3 raqam + 2 harf)
///   - Eski format:    01 123 ABC      (region 2 raqam + 3 raqam + 3 harf)
///   - Maxsus:         01 1234 AB
class PlateValidator {
  // Yangi format: 01A123BC
  static final RegExp _newFormat = RegExp(
    r'\b(\d{2})\s?([A-Z])\s?(\d{3})\s?([A-Z]{2})\b',
  );

  // Eski format: 01123ABC
  static final RegExp _oldFormat = RegExp(
    r'\b(\d{2})\s?(\d{3})\s?([A-Z]{3})\b',
  );

  // 4 raqamli format: 011234AB
  static final RegExp _fourDigitFormat = RegExp(
    r'\b(\d{2})\s?(\d{4})\s?([A-Z]{2})\b',
  );

  /// Matn ichidan barcha mos raqamlarni topadi.
  static List<String> findPlates(String text) {
    final cleaned = text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ');
    final results = <String>{};

    for (final match in _newFormat.allMatches(cleaned)) {
      results.add('${match.group(1)} ${match.group(2)} ${match.group(3)} ${match.group(4)}');
    }
    for (final match in _oldFormat.allMatches(cleaned)) {
      results.add('${match.group(1)} ${match.group(2)} ${match.group(3)}');
    }
    for (final match in _fourDigitFormat.allMatches(cleaned)) {
      results.add('${match.group(1)} ${match.group(2)} ${match.group(3)}');
    }

    return results.toList();
  }

  /// Bitta string raqamga o'xshashmi yoki yo'qligini tekshiradi.
  static bool isValid(String text) {
    final cleaned = text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ');
    return _newFormat.hasMatch(cleaned) ||
        _oldFormat.hasMatch(cleaned) ||
        _fourDigitFormat.hasMatch(cleaned);
  }
}
