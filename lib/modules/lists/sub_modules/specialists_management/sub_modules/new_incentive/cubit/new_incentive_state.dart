part of 'new_incentive_cubit.dart';

class NewIncentiveState extends Equatable {
  final RequestStatus requestStatus;
  final bool isIncentive;
  final double incentiveValue;
  final DateTime? paidAt;
  final String? description;

  const NewIncentiveState({
    this.requestStatus = RequestStatus.initial,
    this.isIncentive = true,
    this.incentiveValue = 0,
    this.paidAt,
    this.description,
  });

  NewIncentiveState copyWith({
    RequestStatus? requestStatus,
    bool? isIncentive,
    double? incentiveValue,
    DateTime? paidAt,
    String? description,
  }) =>
      NewIncentiveState(
        requestStatus: requestStatus ?? this.requestStatus,
        isIncentive: isIncentive ?? this.isIncentive,
        incentiveValue: incentiveValue ?? this.incentiveValue,
        paidAt: paidAt ?? this.paidAt,
        description: description ?? this.description,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        isIncentive,
        incentiveValue,
        paidAt,
        description,
      ];
}
