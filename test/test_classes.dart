import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/constants/app_keys.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() {
  group('Api base helper', () {
    test('Get test', () async {
      await dotenv.load(fileName: ".env");

      print(AppKeys.sentryUrl);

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
