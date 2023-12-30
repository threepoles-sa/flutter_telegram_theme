import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/auth_repository.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthRepository', () {
    late AuthRepository authRepository;

    setUp(() async {
      final ApiBaseHelper apiBaseHelper =  ApiBaseHelper.light();
      authRepository = AuthRepository(
        apiBaseHelper: apiBaseHelper,
      ); // Replace null with your implementation of apiBaseHelper
    });

    // test('login should return a User object when successful', () async {
    //   // Arrange
    //   const String phoneNumber = '1234567890';
    //
    //   // Act
    //   final Either<ApiException, User> result =
    //       await authRepository.login(phoneNumber);
    //
    //   // Assert
    //   expect(result.isRight(), true);
    //   expect(result.getOrElse(() => null), isA<User>());
    // });

    test('register should return true when successful', () async {
      // Arrange
      const String phoneNumber = '966598507600';
      const String password = 'password';
      const String passwordConfirmation = 'password';
      const String email = 'test@example.com';
      const String name = 'Ahmed';
      const String salonName = 'Salon Name';
      const String salonLocation = 'riyadh';

      // Act
      final Either<ApiException, bool> result = await authRepository.register(
        phoneNumber: phoneNumber,
        password: password,
        passwordConfirmation: passwordConfirmation,
        email: email,
        name: name,
        salonName: salonName,
        salonLocation: salonLocation,
      );

      // Assert
      expect(result.isRight(), true);
      expect(result.getOrElse(() => false), true);
    });
  });
}
