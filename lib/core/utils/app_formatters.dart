/// Reusable Value & Text Formatter Utility
class AppFormatters {
  AppFormatters._();

  /// Safe Unicode character constants to prevent encoding degradation
  static const String rupeeSymbol = '\u20B9';
  static const String poundSymbol = '\u00A3';
  static const String bullet = '\u2022';
  static const String emDash = '\u2014';
  static const String enDash = '\u2013';

  static String _formatIndianNumber(String numStr) {
    if (numStr.length <= 3) return numStr;
    final lastThree = numStr.substring(numStr.length - 3);
    final remaining = numStr.substring(0, numStr.length - 3);
    final formattedRemaining = remaining.replaceAllMapped(
      RegExp(r'(\d+?)(?=(\d{2})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '$formattedRemaining,$lastThree';
  }

  /// Formats numbers to Indian Rupee currency string, e.g. 1250 -> "₹1,250"
  static String rupee(num amount, {int decimals = 0}) {
    final isNegative = amount < 0;
    final absAmount = amount.abs();
    final fixed = absAmount.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final integerPart = _formatIndianNumber(parts[0]);
    final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';
    final sign = isNegative ? '-' : '';
    return '$sign$rupeeSymbol$integerPart$decimalPart';
  }

  /// Rate formatters
  static String rupeePerDay(num amount) => '${rupee(amount)}/day';
  static String rupeePerWeek(num amount) => '${rupee(amount)} / week';

  /// Pound formatter
  static String pound(num amount, {int decimals = 2}) {
    return '$poundSymbol${amount.toStringAsFixed(decimals)}';
  }

  /// Formats numbers to currency string with custom symbol
  static String currency(
    num amount, {
    String symbol = rupeeSymbol,
    int decimals = 0,
  }) {
    final fixed = amount.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final integerPart = _formatIndianNumber(parts[0]);
    final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';
    return '$symbol$integerPart$decimalPart';
  }

  /// Distance formatter, e.g. 1.2 -> "1.2 km away"
  static String distance(double km) {
    return '${km.toStringAsFixed(1)} km away';
  }

  /// Compact number formatter, e.g. 15400 -> "15.4K", 2500000 -> "2.5M"
  static String compactNumber(num number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  /// Capitalizes first letter of string
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
