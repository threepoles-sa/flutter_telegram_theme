import 'package:salon_template/data/base/api_base.dart';

export 'package:dartz/dartz.dart';
export 'package:salon_template/constants/endpoints.dart';
export 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';

abstract class AbstractRepository {
  final String specialistId;
  final String salonId;
  final ApiBaseHelper apiBaseHelper;
  final bool isUserSpecialist;

  AbstractRepository({
    required this.apiBaseHelper,
    required this.salonId,
    required this.specialistId,
    required this.isUserSpecialist,
  });
}
