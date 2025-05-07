part of 'update_phone_number_cubit.dart';

final class UpdatePhoneNumberState extends BaseState {
  final Country selectedCountry;

  const UpdatePhoneNumberState({
    required this.selectedCountry,
    super.status = RequestStatus.initial,
  });

  UpdatePhoneNumberState copyWith({
    Country? selectedCountry,
    RequestStatus? status,
  }) =>
      UpdatePhoneNumberState(
        selectedCountry: selectedCountry ?? this.selectedCountry,
        status: status ?? this.status,
      );

  @override
  List<Object?> get props => <Object?>[
        selectedCountry,
        status,
      ];
}
