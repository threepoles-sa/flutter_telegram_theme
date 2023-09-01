import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/models/services_package.dart';

void main() {
  group('Api base helper', () {
    test('Get test', () async {


      final test = ServicesPackage(
          id: 'aaaa',
          price: 22,
          services: [],
          orderCount: 2,
          nameAr: 'عربي',
          nameEn: 'English',
          order: 11,
          deleted: true,
          enabled: false);
      print(test);

      final test1 = ServicesPackage(
          id: 'aaaa',
          price: 22,
          services: [],
          orderCount: 2,
          nameAr: 'عربي',
          nameEn: 'English',
          order: 11,
          deleted: true,
          enabled: false);

      print(test1.getName('en'));
    });
  });
}
