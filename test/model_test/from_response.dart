// import 'package:flutter_test/flutter_test.dart';
// import 'package:sharik_app_core/data/models/user.dart';

// void main() {
//   group('User model', () {
//     test('fromAuthResponse should return valid User object for valid map', () {
//       final Map<String, dynamic> map = <String, dynamic>{
//         'id': '1',
//         'role': 'admin',
//         'status': 'active',
//         'name': 'Test User',
//         'phone': '123456789',
//         'img': 'test.jpg',
//         'email': 'test@test.com',
//         'nationality': 'Testland',
//         'ave_time': '30',
//         'has_password': true,
//       };

//       final User user = User.fromAuthResponse(map);

//       expect(user.id, '1');
//       expect(user.role, UserRole.admin);
//       expect(user.isActivated, true);
//       expect(user.name, 'Test User');
//       expect(user.phoneNumber, '123456789');
//       expect(user.imgUrl, 'test.jpg');
//       expect(user.email, 'test@test.com');
//       expect(user.nationality, 'Testland');
//       expect(user.aveTime, 30);
//       expect(user.hasPassword, true);
//     });

//     test('fromAuthResponse should handle missing fields gracefully', () {
//       final Map<String, dynamic> map = <String, dynamic>{
//         'id': '1',
//         'role': 'admin',
//         'status': 'active',
//         'name': 'Test User',
//       };

//       final User user = User.fromAuthResponse(map);

//       expect(user.id, '1');
//       expect(user.role, UserRole.admin);
//       expect(user.isActivated, true);
//       expect(user.name, 'Test User');
//       expect(user.phoneNumber, null);
//       expect(user.imgUrl, null);
//       expect(user.email, null);
//       expect(user.nationality, null);
//       expect(user.aveTime, 0);
//       expect(user.hasPassword, false);
//     });
//   });

//   group('User model', () {
//     test('fromResponse should return valid User object for valid map', () {
//       final Map<String, dynamic> map = <String, dynamic>{
//         'id': '1',
//         'attributes': <String, Object>{
//           'role': 'admin',
//           'status': 'active',
//           'name': 'Test User',
//           'phone': '123456789',
//           // 'img': 'test.jpg',
//           // 'email': 'test@test.com',
//           'nationality': 'Testland',
//           // 'ave_time': '30',
//           'has_password': true,
//         },
//       };

//       final User user = User.fromResponse(map);

//       // expect(user.id, '1');
//       // expect(user.role, UserRole.admin);
//       // expect(user.isActivated, true);
//       // expect(user.name, 'Test User');
//       // expect(user.phoneNumber, '123456789');
//       // expect(user.imgUrl, 'test.jpg');
//       // expect(user.email, 'test@test.com');
//       // expect(user.nationality, 'Testland');
//       // expect(user.aveTime, 30);
//       // expect(user.hasPassword, true);

//       expect(user.id, '1');
//       expect(user.role, UserRole.admin);
//       expect(user.isActivated, true);
//       expect(user.name, 'Test User');
//       expect(user.phoneNumber, null);
//       expect(user.imgUrl, null);
//       expect(user.email, null);
//     });

//     test('fromResponse should handle missing fields gracefully', () {
//       final Map<String, dynamic> map = <String, dynamic>{
//         'id': '1',
//         'attributes': <String, String>{
//           'role': 'admin',
//           'status': 'active',
//           'name': 'Test User',
//         },
//       };

//       final User user = User.fromResponse(map);

//       expect(user.id, '1');
//       expect(user.role, UserRole.admin);
//       expect(user.isActivated, true);
//       expect(user.name, 'Test User');
//       expect(user.phoneNumber, null);
//       expect(user.imgUrl, null);
//       expect(user.email, null);
//       expect(user.nationality, null);
//       expect(user.aveTime, 0);
//       expect(user.hasPassword, false);
//     });
//   });
// }
