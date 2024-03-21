part of 'lists_cubit.dart';

class ListsState extends Equatable {
  final Salon salon;
  final User user;

  final bool isSalonSetupDone;

  const ListsState({
    required this.salon,
    required this.user,
    required this.isSalonSetupDone,
  });

  ListsState copyWith({
    Salon? salon,
    User? user,
    bool? isSalonSetupDone,
  }) =>
      ListsState(
        salon: salon ?? this.salon,
        user: user ?? this.user,
        isSalonSetupDone: isSalonSetupDone ?? this.isSalonSetupDone,
      );

  @override
  List<Object> get props => <Object>[
        salon,
        user,
        isSalonSetupDone,
      ];
}
