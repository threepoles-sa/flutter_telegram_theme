import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/models/service_type.dart';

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
}
