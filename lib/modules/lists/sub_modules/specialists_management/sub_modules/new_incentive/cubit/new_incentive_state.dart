part of 'new_incentive_cubit.dart';

class NewIncentiveState extends Equatable {
  final RequestStatus requestStatus;
  final RequestStatus moduleStatus;
  final bool isIncentive;
  final double incentiveValue;
  final DateTime? exchangeDate;
  final String? description;
  final List<String> selectedSpecialistId;
  final List<User> allSpecialists;

  const NewIncentiveState({
    this.requestStatus = RequestStatus.initial,
    this.moduleStatus = RequestStatus.initial,
    this.isIncentive = true,
    this.incentiveValue = 0,
    this.exchangeDate,
    this.description,
    this.selectedSpecialistId = const <String>[],
    this.allSpecialists = const <User>[],
  });

  NewIncentiveState copyWith({
    RequestStatus? requestStatus,
    RequestStatus? moduleStatus,
    bool? isIncentive,
    double? incentiveValue,
    DateTime? exchangeDate,
    String? description,
    List<String>? selectedSpecialistId,
    List<User>? allSpecialists,
  }) =>
      NewIncentiveState(
        requestStatus: requestStatus ?? this.requestStatus,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        isIncentive: isIncentive ?? this.isIncentive,
        incentiveValue: incentiveValue ?? this.incentiveValue,
        exchangeDate: exchangeDate ?? this.exchangeDate,
        description: description ?? this.description,
        selectedSpecialistId: selectedSpecialistId ?? this.selectedSpecialistId,
        allSpecialists: allSpecialists ?? this.allSpecialists,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        moduleStatus,
        isIncentive,
        incentiveValue,
        exchangeDate,
        description,
        selectedSpecialistId,
        allSpecialists,
      ];
}
