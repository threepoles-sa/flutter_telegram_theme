import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/user.dart';
part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  Future<void> loadHome() async {
    // 1- Load user data from AppService
    try {
      final User? user = GetIt.I<AppServices>().user;
      if (user != null) {
        emit(state.copyWith(user: user));
      }
    } catch (e) {
      
    }
  }
}
