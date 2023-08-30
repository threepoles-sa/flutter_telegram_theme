// This is an example unit test.
//
// A unit test tests a single function, method, or class. To learn more about
// writing unit tests, visit
// https://flutter.dev/docs/cookbook/testing/unit/introduction

import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/models/base/api_base.dart';

void main() {
  group('Api base helper', () {
    ApiBaseHelper apiBaseHelper = ApiBaseHelper();
    test('Get test', () async {
      await apiBaseHelper.get('random').then((value) {
        print(value.toString());
      });
    });
  });
}
