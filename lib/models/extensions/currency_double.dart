import '../../../constants/app_constants.dart';

extension Currency on double {
  String toCurrency() => kCurrencyFormat.format(this);
}
