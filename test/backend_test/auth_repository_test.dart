import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UserRepository', () {
    late UserRepository authRepository;

  //   setUp(() async {
  //     final ApiBaseHelper apiBaseHelper = ApiBaseHelper.light();
  //     authRepository = UserRepository(
  //       apiBaseHelper: apiBaseHelper,
  //       userId: BigInt.one, salonId: BigInt.one,
  //     ); // Replace null with your implementation of apiBaseHelper
  //   });
  //
  //   test('login should return a User object when successful', () async {
  //     // Arrange
  //     const String phoneNumber = '966598507600';
  //
  //     // Act
  //     final Either<ApiException, String> result =
  //         await authRepository.login(phoneNumber);
  //
  //     // Assert
  //     expect(result.isRight(), true);
  //     // expect(result.getOrElse(() => false), isA<User>());
  //   });
  //
  //   test('register should return true when successful', () async {
  //     // Arrange
  //     const String phoneNumber = '966598507600';
  //     const String password = 'password';
  //     const String passwordConfirmation = 'password';
  //     const String email = 'test@example.com';
  //     const String name = 'Ahmed';
  //     const String salonName = 'Salon Name';
  //     const String salonLocation = 'riyadh';
  //
  //     // Act
  //     final Either<ApiException, bool> result = await authRepository.register(
  //       phoneNumber: phoneNumber,
  //       password: password,
  //       // passwordConfirmation: passwordConfirmation,
  //       // email: email,
  //       name: name,
  //       placeGeometry:
  //           PlaceGeometry(geohash: 'dsds', latitude: 24, longitude: 42),
  //       // salonName: salonName,
  //     );
  //
  //     // Assert
  //     expect(result.isRight(), true);
  //     // expect(result.getOrElse(() => false), true);
  //   });
  });
}
