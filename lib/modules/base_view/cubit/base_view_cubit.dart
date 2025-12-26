import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_state.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';
import 'package:three_poles_core_app/global.dart';

enum SetupStep { services, specialist, workingHours }

class BaseViewCubit extends Cubit<BaseViewState> {
  static const int totalSetupSteps = 3;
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
        if (appServices.user?.roles.any((UserRole r) => r.isAdmin) ?? false) {
          // Check if the salon setup is incomplete
          if (appServices.isAbleToCompleteSetupProcess) {
            int setupProgress = 0;
            if (appServices.salon?.hasSpecialists ?? false) {
              setupProgress++;
            }

            if (appServices.salon?.hasServices ?? false) {
              setupProgress++;
            }

            // Determine if salon working hours are configured by
            // querying the server repository instead of relying on
            // locally cached `auth/me` data.
            bool salonHasWeekDays = appServices.salon?.hasWeekDays ?? false;
            try {
              if (GetIt.I.isRegistered<ApiBaseHelper>()) {
                final SalonRepository salonRepository = SalonRepository(
                  salonId: appServices.salon?.id ?? '',
                  userId: appServices.user?.id ?? '',
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                );

                final Either<ApiException, List<WeekDay>> either =
                    await salonRepository.getSalonWorkingHours();
                either.fold(
                  (_) {
                    // On failure, fall back to cached value from auth/me
                    salonHasWeekDays = appServices.salon?.hasWeekDays ?? false;
                  },
                  (List<WeekDay> salonWeekDays) {
                    salonHasWeekDays = salonWeekDays.isNotEmpty;
                  },
                );
              }
            } catch (_) {
              salonHasWeekDays = appServices.salon?.hasWeekDays ?? false;
            }

            if (salonHasWeekDays) {
              setupProgress++;
            }

            emit(
              state.copyWith(
                showSalonSetupBanner: setupProgress < totalSetupSteps,
                setupProgress: setupProgress,
              ),
            );
          }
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
      final bool isConnected =
          results.isNotEmpty &&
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
    emit(state.copyWith(showSalonSetupBanner: false));
  }

  /// Refactored method to finish a setup step by type
  void finishSetupStep(SetupStep stepType) {
    // Ensure the step is not already completed
    if (state.setupProgress >= totalSetupSteps ||
        state.completedSteps.contains(stepType)) {
      // If the setup is already complete or the step is already done, do nothing
      return;
    }

    final int progress = state.setupProgress + 1;
    final bool isSetupComplete = progress >= totalSetupSteps;

    // Mark the step as completed
    final List<SetupStep> updatedCompletedSteps = List<SetupStep>.from(
      state.completedSteps,
    )..add(stepType);

    if (isSetupComplete) {
      emit(
        state.copyWith(
          showSalonSetupBanner: false,
          setupProgress: totalSetupSteps,
          completedSteps: updatedCompletedSteps,
        ),
      );
    } else {
      emit(
        state.copyWith(
          showSalonSetupBanner: true,
          setupProgress: progress,
          completedSteps: updatedCompletedSteps,
        ),
      );
    }
  }

  // For backward compatibility, you can keep these methods as wrappers:
  void finishServicesSetup() => finishSetupStep(SetupStep.services);
  void finishSpecialistSetup() => finishSetupStep(SetupStep.specialist);
  void finishWorkingHoursSetup() => finishSetupStep(SetupStep.workingHours);

  /// Hide setup snackbar and show banner instead
  void showSetupBanner() {
    emit(state.copyWith(showSalonSetupBanner: true));
  }

  /// Temporarily suppress showing the exit confirmation dialog.
  void setSuppressExitConfirmation(bool suppress) =>
      safeEmit(state.copyWith(suppressExitConfirmation: suppress));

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
