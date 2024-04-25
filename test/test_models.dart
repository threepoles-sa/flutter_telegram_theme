import 'package:country_picker/country_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/utilities/app_functions.dart';

void main() {
  group('Api base helper', () {
    test('Get test', () async {
      const ServiceType test =
          ServiceType(id: 'test', arName: 'arName', enName: 'Hel');

      final ServiceType test2 = test.copyWith.call(arName: 'aer name');

      print(test);
      print(test2);
    });
  });

  group('App functions', () {
    test(
        'extractNumbersFromString should return concatenated numbers from string with digits',
        () {
      const String input =
          '9,223,372,036,854,775,807abc123def-454545grere54541_4545*454';
      const int expectedOutput = 9223372036854775807;

      final int result = AppFunctions.extractNumbersFromString(input);
      logger.i('result: $result');

      expect(result, expectedOutput);
    });

    test('extractNumbersFromString should return 0 for string without digits',
        () {
      const String input = 'abcdef';
      const int expectedOutput = 0;

      final int result = AppFunctions.extractNumbersFromString(input);

      expect(result, expectedOutput);
    });

    test('extractNumbersFromString should handle string with only digits', () {
      const String input = '123456';
      const int expectedOutput = 123456;

      final int result = AppFunctions.extractNumbersFromString(input);

      expect(result, expectedOutput);
    });
  });
}
