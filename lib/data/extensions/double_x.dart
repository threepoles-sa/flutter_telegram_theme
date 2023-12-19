import 'package:salon_template/constants/app_constants.dart';

extension DoubleX on double {
  String get toCurrency => kCurrencyFormat.format(this);
}
