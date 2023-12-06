import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/global.dart';

enum AuthenticationStatus { unknown, authenticated, unauthenticated }

class AuthenticationRepository {
  late final ApiBaseHelper _apiBaseHelper;

  final StreamController<AuthenticationStatus> _controller =
      StreamController<AuthenticationStatus>();

  AuthenticationRepository(this._apiBaseHelper);

  Future<Either<dynamic, User>> logIn({
    required String username,
    required String password,
  }) async {
    try {
      await Future.delayed(
        const Duration(milliseconds: 300),
        () => _controller.add(AuthenticationStatus.authenticated),
      );
      return Right<dynamic, User>(User(name: username));
    } catch (error) {
      logger.e(error);
      return Left<dynamic, User>(error);
    }
  }

  void logOut() {
    _controller.add(AuthenticationStatus.unauthenticated);
  }

  void dispose() => _controller.close();
}
