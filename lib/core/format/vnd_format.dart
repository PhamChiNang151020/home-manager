import "package:intl/intl.dart";

abstract final class VndFormat {
  static final NumberFormat _number = NumberFormat.decimalPattern("vi_VN");

  /// Display text with đ suffix, e.g. `539.000 đ`.
  static String format(double amount) => "${_number.format(amount)} đ";

  /// Mockup MVP amount, e.g. `2.810.000đ`.
  static String dong(double amount) => "${_number.format(amount.round())}đ";

  /// Meter reading with vi_VN grouping, e.g. `1.502`.
  static String meter(double value) {
    if (value == value.roundToDouble()) {
      return _number.format(value.round());
    }
    return _number.format(value);
  }

  /// Short axis label, e.g. `539 k`, `1,2 tr`.
  ///
  /// Scale is chosen from the magnitude so a negative balance shortens the
  /// same way a positive one does.
  static String compact(double amount) {
    final magnitude = amount.abs();
    final sign = amount < 0 ? "-" : "";
    if (magnitude >= 1000000) {
      return "$sign${_number.format(magnitude / 1000000)} tr";
    }
    if (magnitude >= 1000) {
      return "$sign${_number.format(magnitude / 1000)} k";
    }
    return _number.format(amount);
  }

  /// Input / field value without suffix, e.g. `539.000`.
  static String input(double amount) {
    if (amount == 0) return "";
    return _number.format(amount.round());
  }

  static double? parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    var cleaned = trimmed.replaceAll(RegExp(r"[đ\s]"), "");
    cleaned = cleaned.replaceAll(".", "").replaceAll(",", ".");
    return double.tryParse(cleaned);
  }
}
