import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user.dart';

part 'lists_state.dart';

class ListsCubit extends Cubit<ListsState> {
  ListsCubit({
    required User user,
    required Salon salon,
  }) : super(
          ListsState(
            user: user,
            salon: salon,
          ),
        );

  /// Update user
  void updateUser(User user) => emit(state.copyWith(user: user));

  /// Update salon
  void updateSalon(Salon salon) => emit(state.copyWith(salon: salon));
}
