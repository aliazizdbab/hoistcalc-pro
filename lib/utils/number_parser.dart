/// Normalizes Arabic-Indic (٠-٩), Persian (۰-۹), and localized decimal separators
/// so numeric inputs work reliably on Arabic and international Android keyboards.
class NumberParser {
  static const Map<String, String> _digitMap = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
    '٫': '.',
    ',': '.',
    '،': '.',
  };

  static String normalize(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    final buffer = StringBuffer();
    for (var i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];
      buffer.write(_digitMap[ch] ?? ch);
    }
    return buffer.toString();
  }

  static double? parseDouble(String input) {
    final normalized = normalize(input);
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  static int? parseInt(String input) {
    final normalized = normalize(input);
    if (normalized.isEmpty) return null;
    return int.tryParse(normalized);
  }
}
