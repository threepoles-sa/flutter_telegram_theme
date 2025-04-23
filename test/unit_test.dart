// // This is an example unit test.
// //
// // A unit test tests a single function, method, or class. To learn more about
// // writing unit tests, visit
// // https://flutter.dev/docs/cookbook/testing/unit/introduction

// import 'package:flutter_test/flutter_test.dart';
// import 'package:salon_template/data/extensions/date_time_x.dart';
// import 'package:three_poles_core_app/helper/date_time_utils.dart';

// void main() {
//   group('DateTime Extensions', () {
//     test('toServerDateTimeOnlyFormat should return UTC date in ISO 8601 format',
//         () {
//       final DateTime dateTime = DateTime(2022, 12, 31, 13, 45, 30);
//       const String expectedOutput = '2022-12-31T10:45:30.000Z';

//       final String result = dateTime.toServerDateTimeOnlyFormat;

//       expect(result, expectedOutput);
//     });

//     test('toServerDateTimeOnlyFormat should handle leap year', () {
//       final DateTime dateTime = DateTime(2024, 2, 29, 13, 45, 30);
//       const String expectedOutput = '2024-02-29T10:45:30.000Z';

//       final String result = dateTime.toServerDateTimeOnlyFormat;

//       expect(result, expectedOutput);
//     });

//     test('toServerDateTimeOnlyFormat should handle time at midnight', () {
//       final DateTime dateTime = DateTime(2022, 12, 31, 0, 0, 0);
//       const String expectedOutput = '2022-12-30T21:00:00.000Z';

//       final String result = dateTime.toServerDateTimeOnlyFormat;

//       expect(result, expectedOutput);
//     });

//     // Parsing date time from server
//     test('fromServerDateTimeFormat should return UTC date in ISO 8601 format',
//         () {
//       const String dateTimeString = '2022-12-31T10:45:30.000Z';
//       final DateTime expectedOutput = DateTime(2022, 12, 31, 13, 45, 30);

//       final DateTime result =
//           DateTimeUtils.parseServerDateTime(dateTimeString) ?? DateTime.now();

//       expect(result, expectedOutput);
//     });
//   });
// }
