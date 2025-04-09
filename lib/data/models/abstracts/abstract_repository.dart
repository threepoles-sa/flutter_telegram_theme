import 'package:three_poles_core_app/data/base/api_base.dart';

export 'package:dartz/dartz.dart';
export 'package:dio/dio.dart';
export 'package:salon_template/constants/endpoints.dart';
export 'package:three_poles_core_app/data/base/api_base.dart';

abstract class AbstractRepository {
  final ApiBaseHelper apiBaseHelper;
  String? userId;
  String? salonId;

  AbstractRepository({
    required this.apiBaseHelper,
    required this.userId,
    required this.salonId,
  });
}
