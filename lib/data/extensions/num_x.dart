import 'package:salon_template/constants/app_constants.dart';

extension NumX on num {
  String get toCurrency => kCurrencyFormat.format(this);
}
