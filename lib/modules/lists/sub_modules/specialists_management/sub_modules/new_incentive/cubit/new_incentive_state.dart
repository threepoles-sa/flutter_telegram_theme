part of 'new_incentive_cubit.dart';

class NewIncentiveState extends Equatable {
  final RequestStatus requestStatus;
  final bool isIncentive;
  final double incentiveValue;
  final DateTime? exchangeDate;
  final String? description;

  const NewIncentiveState({
    this.requestStatus = RequestStatus.initial,
    this.isIncentive = true,
    this.incentiveValue = 0,
    this.exchangeDate,
    this.description,
  });

  NewIncentiveState copyWith({
    RequestStatus? requestStatus,
    bool? isIncentive,
    double? incentiveValue,
    DateTime? exchangeDate,
    String? description,
  }) =>
      NewIncentiveState(
        requestStatus: requestStatus ?? this.requestStatus,
        isIncentive: isIncentive ?? this.isIncentive,
        incentiveValue: incentiveValue ?? this.incentiveValue,
        exchangeDate: exchangeDate ?? this.exchangeDate,
        description: description ?? this.description,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        isIncentive,
        incentiveValue,
        exchangeDate,
        description,
      ];
}
