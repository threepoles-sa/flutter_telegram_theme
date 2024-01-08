import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/base/api_base.dart';

void main() {
  group('Api base helper', () {
    test('Get test', () async {
      ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance();
      await apiBaseHelper
          .get('comments')
          .then((Response<Map<String, dynamic>> value) {
        print(value.toString());
      });
    });
  });
}
