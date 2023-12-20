import 'package:salon_template/data/models/specialist.dart';

extension SpecialistsListX on List<Specialist> {
  List<Specialist> getActive({List<String>? exceptIds}) => (exceptIds != null
          ? where(
              (Specialist specialist) =>
                  specialist.active || exceptIds.contains(specialist.id),
            )
          : where((Specialist specialist) => specialist.active))
      .toList();

  List<Specialist> getInactive({List<String>? exceptIds}) => (exceptIds != null
          ? where(
              (Specialist specialist) =>
                  !specialist.active || exceptIds.contains(specialist.id),
            )
          : where((Specialist specialist) => !specialist.active))
      .toList();
}
