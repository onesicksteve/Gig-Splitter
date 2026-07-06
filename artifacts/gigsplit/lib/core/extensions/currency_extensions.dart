import 'package:intl/intl.dart';

extension DoubleAsCurrency on double {
  /// Format as GBP currency, e.g. "£1,250.00"
  String get gbp => NumberFormat.currency(symbol: '£', decimalDigits: 2).format(this);

  /// Format as compact GBP, e.g. "£1.25k"
  String get gbpCompact => NumberFormat.compactCurrency(symbol: '£').format(this);

  /// Format with 0 decimals if whole, 2 if fractional.
  String get gbpSmart {
    if (this == truncateToDouble()) {
      return NumberFormat.currency(symbol: '£', decimalDigits: 0).format(this);
    }
    return gbp;
  }
}
