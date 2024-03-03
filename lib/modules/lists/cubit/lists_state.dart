part of 'lists_cubit.dart';

class ListsState extends Equatable {
  final Salon salon;
  final User user;

  const ListsState({
    required this.salon,
    required this.user,
  });

  ListsState copyWith({
    Salon? salon,
    User? user,
  }) =>
      ListsState(
        salon: salon ?? this.salon,
        user: user ?? this.user,
      );

  @override
  List<Object> get props => <Object>[
        salon,
        user,
      ];
}
