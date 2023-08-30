import '../models/specialist.dart';

extension AppointmentList on List<Specialist> {
  List<Specialist> getActive({List<String>? exceptIds}) => (exceptIds != null
          ? where((specialist) =>
              specialist.active || exceptIds.contains(specialist.id))
          : where((specialist) => specialist.active))
      .toList();
}
