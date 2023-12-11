import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/global.dart';

enum AuthenticationStatus { unknown, authenticated, unauthenticated }

class AuthenticationRepository {
  final ApiBaseHelper _apiBaseHelper;

  AuthenticationRepository(this._apiBaseHelper);

  Future<Either<dynamic, User>> logIn({
    required String username,
    required String password,
  }) async {
    try {
      await Future.delayed(
        const Duration(milliseconds: 300),
      );
      return Right<dynamic, User>(User(name: username));
    } catch (error) {
      logger.e(error);
      return Left<dynamic, User>(error);
    }
  }

  void logOut() {}
}
