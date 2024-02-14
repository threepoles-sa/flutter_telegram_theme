import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

part 'switch_account_state.dart';

class SwitchAccountCubit extends Cubit<SwitchAccountState> {
  final UserRepository _userRepository;

  SwitchAccountCubit(
    this._userRepository,
  ) : super(
          const SwitchAccountState(
            users: <User>[
              User(
                name: 'Ahmed',
                phoneNumber: '966123456789',
                nationality: 'EG',
                isSupervisor: true,
                isSpecialist: false,
              ),
              User(
                id: '2',
                name: 'Mohammed',
                phoneNumber: '966123456789',
                nationality: 'SA',
                isSupervisor: false,
              ),
              User(
                id: '3',
                name: 'Ali',
                phoneNumber: '966123456789',
                nationality: 'SA',
                isSupervisor: true,
              ),
              User(
                id: '4',
                name: 'Khalid',
                nationality: 'JP',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
              User(
                id: '5',
                name: 'Abdullah',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
              User(
                id: '6',
                name: 'Nasser',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
            ],
          ),
        );


  /// Get all users.
  Future<void> getUsers({
    required BuildContext context,
    String? expectedUserId,
  }) async {
    try {
      await _userRepository.getUsers().then(
            (Either<ApiException, List<User>> value) =>
                value.fold((ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              context.showErrorSnackBar(message: l.message);
            }, (List<User> result) {
              final List<User> users = result;
              users.removeWhere((User user) => user.id == expectedUserId);
              emit(state.copyWith(users: users));
            }),
          );
    } catch (e) {
      context.showErrorSnackBar(message: LocaleKeys.error_happend.tr());

      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
