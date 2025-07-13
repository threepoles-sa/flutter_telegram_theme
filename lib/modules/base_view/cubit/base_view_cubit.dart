import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

      _connectivitySubscription =
          ConnectivityHelper.instance.connectivityStream.listen(_onConnectivityChanged);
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

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    _toastToBannerTimer?.cancel();
    return super.close();
  }
}
