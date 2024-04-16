import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/extensions/list_extension.dart';

void main() {
  group('ListExtension', () {
    test('getDifference should return difference between two lists', () {
      final List<int> list1 = <int>[1, 2, 3, 4, 5];
      final List<int> list2 = <int>[4, 5, 6, 7, 8];
      final List<int> expectedDifference = <int>[1, 2, 3];

      final List<int> result = list1.getDifference(list2);

      expect(result, expectedDifference);
    });

    test('getDifference should return empty list when lists are identical', () {
      final List<int> list1 = <int>[1, 2, 3, 4, 5];
      final List<int> list2 = <int>[1, 2, 3, 4, 5];

      final List<int> result = list1.getDifference(list2);

      expect(result, isEmpty);
    });

    test('getDifference should return original list when comparative list is empty', () {
      final List<int> list1 = <int>[1, 2, 3, 4, 5];
      final List<int> list2 = <int>[];

      final List<int> result = list1.getDifference(list2);

      expect(result, list1);
    });
  });
}