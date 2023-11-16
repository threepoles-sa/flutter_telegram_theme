import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../global.dart';
import '../base/api_base.dart';
import '../models/user.dart';

enum AuthenticationStatus { unknown, authenticated, unauthenticated }

class AuthenticationRepository {
  late final ApiBaseHelper _apiBaseHelper;

  final StreamController<AuthenticationStatus> _controller =
      StreamController<AuthenticationStatus>();

  AuthenticationRepository._(this._apiBaseHelper);

  static Future<AuthenticationRepository> instance() async {
    return AuthenticationRepository._(await ApiBaseHelper.instance());
  }


  Future<Either<dynamic, User>> logIn({
    required String username,
    required String password,
  }) async {
    try {
      await Future.delayed(
        const Duration(milliseconds: 300),
        () => _controller.add(AuthenticationStatus.authenticated),
      );
      return Right(User(name: username));
    } catch (error) {
      logger.e(error);
      return Left(error);
    }
  }

  void logOut() {
    _controller.add(AuthenticationStatus.unauthenticated);
  }

  void dispose() => _controller.close();
}
