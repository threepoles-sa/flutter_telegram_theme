import 'package:salon_template/data/base/api_base.dart';

export 'package:dartz/dartz.dart';
export 'package:dio/dio.dart';
export 'package:salon_template/constants/endpoints.dart';
export 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';

abstract class AbstractRepository {
  final ApiBaseHelper apiBaseHelper;
  String? specialistId;
  String? salonId;
  bool? isUserSpecialist;

  AbstractRepository({
    required this.apiBaseHelper,
    this.salonId,
    this.specialistId,
    this.isUserSpecialist,
  });
}
