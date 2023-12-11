import 'package:salon_template/data/base/api_base.dart';

abstract class AbstractRepository {
  final String specialistId;
  final String salonId;
  final ApiBaseHelper apiBaseHelper;
  final bool isUserSpecialist ;
  AbstractRepository({
    required this.apiBaseHelper,
    required this.salonId,
    required this.specialistId,
    required this.isUserSpecialist,
  });
}
