import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_state.dart';
import 'package:three_poles_core_app/global.dart';

class BaseViewCubit extends Cubit<BaseViewState> {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _toastToBannerTimer;
  final Function(List<ConnectivityResult>)? onConnectivityChanged;

  BaseViewCubit({this.onConnectivityChanged}) : super(BaseViewState.initial()) {
    _init();
  }
  Future<void> _init() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      emit(
        state.copyWith(
          isConnected: isConnected,
          showConnectivityBanner: !isConnected,
          connectivityDisplayMode: ConnectivityDisplayMode.toast,
        ),
      );

      if (!isConnected) {
        _startToastToBannerTimer();
      }

      _connectivitySubscription = ConnectivityHelper.instance.connectivityStream
          .listen(_onConnectivityChanged);

      if (GetIt.I.isRegistered<AppServices>()) {
        final AppServices appServices = GetIt.I<AppServices>();
        if (appServices.isAbleToCompleteSetupProcess) {
          int setupProgress = 0;
          
          if (appServices.salon?.hasSpecialists ?? false) {
            setupProgress++;
          }

          if (appServices.salon?.hasServices ?? false) {
            setupProgress++;
          }
          
          if (appServices.salon?.hasWeekDays ?? false) {
            setupProgress++;
          }

          emit(
            state.copyWith(
              showSalonSetupBanner: setupProgress < 3,
              setupProgress: setupProgress,
            ),
          );
        }
      }
    } catch (e, s) {
      logger.e(
        'Error initializing connectivity monitoring',
        error: e,
        stackTrace: s,
      );
    }
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    try {
      final bool isConnected = results.isNotEmpty &&
          results.any(
            (ConnectivityResult result) => result != ConnectivityResult.none,
          );
      final bool previousConnectionStatus = state.isConnected;
      onConnectivityChanged?.call(results);
      if (isConnected && !previousConnectionStatus) {
        _toastToBannerTimer?.cancel();
        if (!isClosed) {
          emit(
            state.copyWith(
              isConnected: true,
              showConnectivityBanner: true,
              showOnlineToast: true,
            ),
          );
        }

        Future<void>.delayed(const Duration(seconds: 3), () {
          if (!isClosed && state.isConnected && state.showOnlineToast) {
            emit(
              state.copyWith(
                showConnectivityBanner: false,
                showOnlineToast: false,
              ),
            );
          }
        });
      } else if (!isConnected && previousConnectionStatus) {
        if (!isClosed) {
          emit(
            state.copyWith(
              isConnected: false,
              showConnectivityBanner: true,
              connectivityDisplayMode: ConnectivityDisplayMode.toast,
              showOnlineToast: false,
            ),
          );
        }
        _startToastToBannerTimer();
      }
    } catch (e, s) {
      logger.e('Error handling connectivity change', error: e, stackTrace: s);
    }
  }

  void toggleConnectivityDisplayMode() {
    if (!state.isConnected && !isClosed) {
      _toastToBannerTimer?.cancel();
      if (state.connectivityDisplayMode == ConnectivityDisplayMode.toast) {
        emit(
          state.copyWith(
            connectivityDisplayMode: ConnectivityDisplayMode.banner,
          ),
        );
      } else {
        emit(
          state.copyWith(
            connectivityDisplayMode: ConnectivityDisplayMode.toast,
          ),
        );
        _startToastToBannerTimer();
      }
    }
  }

  void _startToastToBannerTimer() {
    _toastToBannerTimer?.cancel();
    _toastToBannerTimer = Timer(const Duration(seconds: 5), () {
      if (!isClosed &&
          !state.isConnected &&
          state.connectivityDisplayMode == ConnectivityDisplayMode.toast) {
        emit(
          state.copyWith(
            connectivityDisplayMode: ConnectivityDisplayMode.banner,
          ),
        );
      }
    });
  }

  /// Show salon setup banner
  void showSalonSetupBanner() {
    emit(state.copyWith(showSalonSetupBanner: true));
  }

  /// Hide salon setup banner
  void hideSalonSetupBanner() {
    emit(
      state.copyWith(
        showSalonSetupBanner: false,
      ),
    );
  }

  void hideSetupWidgets() => emit(
        state.copyWith(
          showSalonSetupBanner: false,
          setupProgress: 3,
        ),
      );

  // /// Check if salon setup is needed and show/hide banner accordingly
  // /// This could be called when user data is loaded to determine if setup is needed
  // void checkSalonSetupStatus({
  //   bool? isSpecialistsCompleted,
  //   bool? isServicesCompleted,
  //   bool? isWorkingHoursCompleted,
  // }) {
  //   final bool needsSetup = !hasSpecialists || !hasServices;
  //   final double progress = ((hasSpecialists ? 1 : 0) +
  //           (hasServices ? 1 : 0) +
  //           (hasWeekDays ? 1 : 0)) /
  //       3.0;

  //   // If salon has no specialists and services, show banner instead of snackbar
  //   if (!hasSpecialists && !hasServices) {
  //     emit(
  //       state.copyWith(
  //         showSalonSetupBanner: true,
  //         showSetupSnackbar: false,
  //         setupProgress: progress,
  //       ),
  //     );
  //   } else if (needsSetup || !hasWeekDays) {
  //     // Show snackbar for partial setup
  //     emit(
  //       state.copyWith(
  //         showSalonSetupBanner: false,
  //         showSetupSnackbar: true,
  //         setupProgress: progress,
  //       ),
  //     );
  //   } else {
  //     // Setup complete, hide both
  //     emit(
  //       state.copyWith(
  //         showSalonSetupBanner: false,
  //         showSetupSnackbar: false,
  //         setupProgress: 1.0,
  //       ),
  //     );
  //   }
  // }

  void finishServicesSetup() {
    final int progress = state.setupProgress + 1;
    final bool isSetupComplete = progress >= 3;
    if (isSetupComplete) {
      emit(
        state.copyWith(
          showSalonSetupBanner: false,
          setupProgress: 3,
        ),
      );
    } else {
      emit(
        state.copyWith(
          showSalonSetupBanner: true,
          setupProgress: progress,
        ),
      );
    }
  }

  void finishSpecialistSetup() {
    final int progress = state.setupProgress + 1;
    final bool isSetupComplete = progress >= 3;
    if (isSetupComplete) {
      emit(
        state.copyWith(
          showSalonSetupBanner: false,
          setupProgress: 3,
        ),
      );
    } else {
      emit(
        state.copyWith(
          showSalonSetupBanner: true,
          setupProgress: progress,
        ),
      );
    }
  }

  void finishWorkingHoursSetup() {
    final int progress = state.setupProgress + 1;
    final bool isSetupComplete = progress >= 3;
    if (isSetupComplete) {
      emit(
        state.copyWith(
          showSalonSetupBanner: false,
          setupProgress: 3,
        ),
      );
    } else {
      emit(
        state.copyWith(
          showSalonSetupBanner: true,
          setupProgress: progress,
        ),
      );
    }
  }

  /// Hide setup snackbar and show banner instead
  void showSetupBanner() {
    emit(
      state.copyWith(
        showSalonSetupBanner: true,
      ),
    );
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    _toastToBannerTimer?.cancel();

    if (GetIt.I.isRegistered<BaseViewCubit>()) {
      GetIt.I.unregister<BaseViewCubit>();
    }

    return super.close();
  }
}
