import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_website_management/cubit/salon_path_state.dart';
import 'package:salon_template/modules/reservation_website_management/data/salon_path_repository.dart';
import 'package:salon_template/modules/reservation_website_management/helper/path_validator.dart';
import 'package:salon_template/modules/reservation_website_management/models/salon_path_model.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

class SalonPathCubit extends Cubit<SalonPathState> {
  final SalonPathRepository _repo;
  Timer? _debounce;

  SalonPathCubit(this._repo) : super(SalonPathState.initial()) {
    _load();
  }

  Future<void> _load() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      // Fetch current and previous paths in parallel
      final List<dynamic> results = await Future.wait<dynamic>(
        <Future<dynamic>>[_repo.getCurrentPath(), _repo.getPreviousPath()],
      );

      final Either<ApiException, SalonPath> currentResult =
          results[0] as Either<ApiException, SalonPath>;
      final Either<ApiException, SalonPath> previousResult =
          results[1] as Either<ApiException, SalonPath>;

      ApiException? firstError;
      SalonPath? currentData;
      SalonPath? previousData;

      currentResult.fold((ApiException error) {
        logger.w('SalonPathRepository.getCurrentPath error: ${error.message}');
        firstError ??= error;
      }, (SalonPath data) => currentData = data);

      previousResult.fold((ApiException error) {
        logger.w('SalonPathRepository.getPreviousPath error: ${error.message}');
        firstError ??= error;
      }, (SalonPath data) => previousData = data);

      if (currentData == null && previousData == null) {
        // Both failed
        if (!isClosed) {
          emit(
            state.copyWith(
              requestStatus: RequestStatus.failure,
              errorMessage: firstError?.message ?? 'Failed to load salon path',
            ),
          );
        }
        return;
      }

      // Merge results: prefer currentData.current for current, and previousData.previous for previous
      final SalonPath merged = SalonPath(
        current: currentData?.current ?? previousData?.current ?? '',
        previous: previousData?.previous ?? currentData?.previous,
        previousExpiresAt:
            previousData?.previousExpiresAt ?? currentData?.previousExpiresAt,
        canChangePath:
            previousData?.canChangePath ?? currentData?.canChangePath ?? true,
      );

      if (!isClosed) {
        emit(
          state.copyWith(
            data: merged,
            requestStatus: RequestStatus.success,
            checkingAvailability: false,
            available: null,
            candidate: null,
            errorMessage: null,
          ),
        );
      }
    } catch (e, s) {
      logger.e(
        'Unexpected error in SalonPathCubit._load',
        error: e,
        stackTrace: s,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: e.toString(),
          ),
        );
      }
    }
  }

  void checkCandidate(String candidate) {
    final SalonPathState currentState = state;
    final String normalized = candidate.trim();
    emit(
      currentState.copyWith(
        checkingAvailability: true,
        available: null,
        candidate: normalized,
      ),
    );
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final Either<ApiException, bool> result = await _repo.checkAvailability(
          normalized,
        );
        result.fold(
          (ApiException error) {
            logger.e(
              'SalonPathRepository.checkAvailability error: ${error.message}',
            );
            if (!isClosed) {
              emit(
                state.copyWith(
                  requestStatus: RequestStatus.failure,
                  errorMessage: error.message,
                ),
              );
            }
          },
          (bool avail) {
            final SalonPathState s = state;
            if (!isClosed) {
              emit(
                s.copyWith(
                  checkingAvailability: false,
                  available: avail,
                  candidate: normalized,
                ),
              );
            }
          },
        );
      } catch (e, s) {
        logger.e(
          'Unexpected error in SalonPathCubit.checkCandidate',
          error: e,
          stackTrace: s,
        );
        if (!isClosed) {
          emit(
            state.copyWith(
              requestStatus: RequestStatus.failure,
              errorMessage: e.toString(),
            ),
          );
        }
      }
    });
  }

  void inputChanged(String raw) {
    final String normalized = raw.trim();
    emit(state.copyWith(candidate: normalized));

    final String? validationError = validateSalonPath(normalized);
    if (validationError == null) {
      // checkCandidate(normalized);
    } else {
      resetAvailability();
    }
  }

  void resetAvailability() {
    _debounce?.cancel();
    emit(
      state.copyWith(
        checkingAvailability: false,
        available: null,
        candidate: null,
      ),
    );
  }

  Future<bool> save(String newPath) async {
    final String trimmed = newPath.trim();
    final String? validationError = validateSalonPath(trimmed);
    if (validationError != null) {
      if (!isClosed) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: validationError,
          ),
        );
      }
      return false;
    }

    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      final Either<ApiException, SalonPath> result = await _repo.save(trimmed);
      return result.fold(
        (ApiException error) {
          logger.e('SalonPathRepository.save error: ${error.message}');
          if (!isClosed) {
            emit(
              state.copyWith(
                requestStatus: RequestStatus.failure,
                errorMessage: error.message,
              ),
            );
          }
          return false;
        },
        (SalonPath saved) async {
          if (!isClosed) {
            // notify listeners of success before reloading data
            emit(state.copyWith(justSaved: true));
            await _load();
          }
          return true;
        },
      );
    } catch (e, s) {
      logger.e(
        'Unexpected error in SalonPathCubit.save',
        error: e,
        stackTrace: s,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: e.toString(),
          ),
        );
      }
      return false;
    }
  }

  Future<void> reusePrevious() async {
    final String? prev = state.data?.previous;
    if (prev == null || prev.isEmpty) {
      if (!isClosed) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: LocaleKeys.no_previous_path_available.tr(),
          ),
        );
      }
      return;
    }

    await save(prev);
  }

  void clearError() => emit(state.copyWith(errorMessage: null));

  void acknowledgeSaved() {
    if (state.justSaved) {
      emit(state.copyWith(justSaved: false));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
