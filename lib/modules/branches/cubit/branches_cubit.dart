import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_management_repository.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:sharik_app_core/data/extensions/organization_list_extension.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'branches_state.dart';

class BranchesCubit extends Cubit<BranchesState> {
  final SalonRepository salonRepository;
  Timer? _searchDebounce;
  int _organizationRequestSeq = 0;
  int _latestOrganizationRequest = 0;

  static const Duration _searchDebounceDuration = Duration(milliseconds: 350);

  final AppServices? _appServices = GetIt.I.isRegistered<AppServices>()
      ? GetIt.I<AppServices>()
      : null;
  late final Salon? currentSalon = _appServices?.salon;
  final NavigationCubit? _navigationCubit =
      GetIt.I.isRegistered<NavigationCubit>()
      ? GetIt.I<NavigationCubit>()
      : null;

  BranchesCubit(this.salonRepository, {String? salonInvitationCode})
    : super(const BranchesState()) {
    // If invite codes were provided (e.g. from deep link), attempt to fetch the corresponding invitation request immediately so we can show a loading state while fetching instead of waiting for the user to click "Join"
    if (salonInvitationCode.isNotBlank) {
      // fetchInvitationRequest(salonInvitationCode: salonInvitationCode);
    } else {
      // Fetch invitations on initialization
      _fetchInvitations();
    }
  }

  Future<void> loadBranches({String? query}) async {
    final String normalizedQuery = (query ?? state.searchQuery).trim();
    final int requestId = ++_organizationRequestSeq;
    _latestOrganizationRequest = requestId;

    // Mark appropriate request status depending on whether this is a search or a full load.
    if (normalizedQuery.isEmpty) {
      emit(
        state.copyWith(
          status: RequestStatus.loading,
          searchRequestStatus: RequestStatus.initial,
          searchQuery: normalizedQuery,
          trialAvailabilityByOrganizationId: const <String, bool>{},
          clearErrorMessage: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          searchRequestStatus: RequestStatus.loading,
          searchQuery: normalizedQuery,
          trialAvailabilityByOrganizationId: const <String, bool>{},
          clearErrorMessage: true,
        ),
      );
    }

    final Either<ApiException, List<Organization>> result =
        await salonRepository.getOrganizations(
          name: normalizedQuery.isEmpty ? null : normalizedQuery,
          retrieveWithSubscriptions: true,
        );

    if (requestId != _latestOrganizationRequest) {
      return;
    }

    result.fold(
      (ApiException error) {
        if (normalizedQuery.isEmpty) {
          emit(
            state.copyWith(
              status: RequestStatus.failure,
              errorMessage: error.message,
            ),
          );
        } else {
          emit(
            state.copyWith(
              searchRequestStatus: RequestStatus.failure,
              errorMessage: error.message,
            ),
          );
        }
      },
      (List<Organization> organizations) {
        final Organization? activeOrg = organizations.activeOrganization(
          currentSalon?.id ?? '',
        );
        if (normalizedQuery.isEmpty) {
          emit(
            state.copyWith(
              status: RequestStatus.success,
              organizations: organizations,
              expandedOrganizationId: activeOrg?.id,
              activeOrganization: activeOrg,
              filteredOrganizations: null,
            ),
          );
        } else {
          emit(
            state.copyWith(
              searchRequestStatus: RequestStatus.success,
              organizations: organizations,
              expandedOrganizationId: activeOrg?.id,
              activeOrganization: activeOrg,
              filteredOrganizations: null,
            ),
          );
        }

        _loadOrganizationsTrialAvailability(organizations, requestId);
      },
    );
  }

  Future<void> _loadOrganizationsTrialAvailability(
    List<Organization> organizations,
    int requestId,
  ) async {
    try {
      final AppServices? appServices = _appServices;
      final SubscriptionManagementRepository repo =
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            userId: appServices?.user?.id?.toString() ?? '0',
            salonId: appServices?.salon?.id?.toString() ?? '0',
          );

      // sequentially request availability to ensure each call's headers stay
      // isolated. parallel requests were causing header overrides previously.
      final List<MapEntry<String, bool>?> values = <MapEntry<String, bool>?>[];
      for (final Organization org in organizations) {
        final String? orgId = org.id;
        final List<Salon> salons = org.salons.toList();
        final String? firstSalonId = salons.isNotEmpty ? salons.first.id : null;

        if (orgId == null ||
            orgId.isEmpty ||
            firstSalonId == null ||
            firstSalonId.isEmpty) {
          values.add(null);
          continue;
        }

        try {
          final Either<ApiException, bool> result = await repo.isTrialAvailable(
            salonId: firstSalonId,
          );
          values.add(
            MapEntry<String, bool>(
              orgId,
              result.fold(
                (ApiException _) => false,
                (bool available) => available,
              ),
            ),
          );
        } catch (_) {
          values.add(null);
        }
      }

      if (requestId != _latestOrganizationRequest || isClosed) {
        return;
      }

      final Map<String, bool> availabilityByOrg = <String, bool>{
        for (final MapEntry<String, bool>? entry in values)
          if (entry != null) entry.key: entry.value,
      };

      emit(
        state.copyWith(trialAvailabilityByOrganizationId: availabilityByOrg),
      );
    } catch (_) {
      if (requestId != _latestOrganizationRequest || isClosed) {
        return;
      }

      emit(
        state.copyWith(
          trialAvailabilityByOrganizationId: const <String, bool>{},
        ),
      );
    }
  }

  /// Reload all data used by Branches module.
  /// This includes organizations list and invitations, and can optionally
  /// reset active search query to ensure full data is fetched.
  Future<void> reloadAllData({bool resetSearch = false}) async {
    if (resetSearch) {
      emit(
        state.copyWith(
          searchQuery: '',
          searchRequestStatus: RequestStatus.initial,
          clearErrorMessage: true,
        ),
      );
    }

    await Future.wait(<Future<void>>[
      loadBranches(query: resetSearch ? '' : state.searchQuery),
      _fetchInvitations(),
    ]);
  }

  void setSearchQuery(String query) {
    final String normalized = query.trim();

    emit(
      state.copyWith(
        searchQuery: normalized,
        clearErrorMessage: true,
        searchRequestStatus: normalized.isEmpty
            ? RequestStatus.initial
            : RequestStatus.loading,
      ),
    );

    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (isClosed) {
        return;
      }
      loadBranches(query: normalized);
    });
  }

  Future<bool> selectBranch(Salon salon) async {
    emit(state.copyWith(switchingBranchId: salon.id, clearErrorMessage: true));

    try {
      final String salonId = salon.id ?? '';
      if (salonId.isEmpty) {
        emit(
          state.copyWith(
            switchingBranchId: null,
            errorMessage: LocaleKeys.error_happened.tr(),
          ),
        );
        return false;
      }

      final Either<ApiException, void> switchResult = await salonRepository
          .selectActiveSalon(salonId: salonId);

      if (switchResult.isLeft()) {
        final ApiException error = switchResult.swap().getOrElse(
          () => UnknownException(message: LocaleKeys.error_happened.tr()),
        );
        emit(
          state.copyWith(switchingBranchId: null, errorMessage: error.message),
        );
        return false;
      }

      // Immediately update ApiBaseHelper header so concurrent requests during
      // the refresh use the newly-selected salon.
      try {
        await GetIt.I<AppServices>().setActiveSalonId(salonId);
      } catch (_) {
        // ignore - proceed to refresh
      }

      final Either<ApiException, Tuple2<Salon?, User>>? refreshedResult =
          await _appServices?.requestCurrentUser();

      final Tuple2<Salon?, User>? refreshedData = refreshedResult?.fold(
        (_) => null,
        (Tuple2<Salon?, User> value) => value,
      );
      // If the server returned null salon (race condition / API hiccup after
      // selectActiveSalon), fall back to the salon the user just selected so
      // in-memory state is consistent with the persisted activeSalonId.
      final Salon effectiveSalon = refreshedData?.value1 ?? salon;

      if (refreshedData != null) {
        // If NavigationCubit is not available or already closed, fall back to
        // updating AppServices (which persists the salon/user state).
        if (_navigationCubit != null && !_navigationCubit.isClosed) {
          try {
            _navigationCubit.setUser(refreshedData.value2);
            // Restore salon in memory if API didn't return one
            if (refreshedData.value1 == null) {
              await _appServices?.updateSalon(effectiveSalon);
            }
          } catch (err, st) {
            logger.w(
              'NavigationCubit.setUser failed (possibly closed)',
              error: err,
              stackTrace: st,
            );
            await _appServices?.updateSalon(effectiveSalon);
          }
        } else {
          await _appServices?.updateSalon(effectiveSalon);
        }
      } else {
        await _appServices?.updateSalon(effectiveSalon);
      }

      emit(state.copyWith(switchingBranchId: null));
      return true;
    } catch (error) {
      emit(
        state.copyWith(switchingBranchId: null, errorMessage: error.toString()),
      );
      return false;
    } finally {
      emit(state.copyWith(clearSwitchingBranchId: true));
    }
  }

  Future<void> selectOrganization(String organizationId) async {
    emit(state.copyWith(expandedOrganizationId: organizationId));
  }

  Future<Either<ApiException, void>> joinByInviteCode({
    required InvitationRequestResponse action,
    String? salonInvitationCode,
  }) async {
    emit(
      state.copyWith(
        joinStatus: RequestStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<ApiException, void> result =
        salonInvitationCode != null && salonInvitationCode.isNotEmpty
        ? await salonRepository.manageSalonInvitation(
            invitationId: salonInvitationCode,
            action: action,
          )
        : Left<BadRequestException, void>(
            BadRequestException(message: LocaleKeys.error_happened.tr()),
          );

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            joinStatus: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
      },
      (_) {
        emit(state.copyWith(joinStatus: RequestStatus.success));
        // Reset transient status shortly after emitting so listeners can react once.
        Future.microtask(
          () => emit(state.copyWith(joinStatus: RequestStatus.initial)),
        );
      },
    );

    return result;
  }

  // Future<Either<ApiException, void>> fetchInvitationRequest({
  //   String? salonInvitationCode,
  // }) async {
  //   emit(state.copyWith(joinStatus: RequestStatus.loading));

  //   final Either<ApiException, Salon> result = await salonRepository
  //       .getSalonByPublicCode(code: salonInvitationCode ?? '');

  //   return result.fold(
  //     (ApiException error) {
  //       emit(
  //         state.copyWith(
  //           joinStatus: RequestStatus.failure,
  //           errorMessage: error.message,
  //         ),
  //       );
  //       return Left(error);
  //     },
  //     (Salon salon) {
  //       emit(
  //         state.copyWith(
  //           joinStatus: RequestStatus.success,
  //           pendingInvitationResponse: salon,
  //         ),
  //       );
  //       // Reset transient status shortly after emitting so listeners can react once.
  //       // Note: keep `pendingInvitationResponse` until the user acts on it (accept/reject/dismiss).
  //       Future.microtask(
  //         () => emit(state.copyWith(joinStatus: RequestStatus.initial)),
  //       );
  //       return Right(null);
  //     },
  //   );
  // }

  /// Manage the currently pending invitation (accept/reject).
  /// Returns `true` when the operation succeeds, otherwise `false`.
  Future<bool> managePendingInvitation({
    required InvitationRequestResponse action,
  }) async {
    final InvitationRequest? invitation = state.pendingInvitationResponse;
    if (invitation == null || (invitation.id ?? '').isEmpty) {
      emit(state.copyWith(errorMessage: LocaleKeys.error_happened.tr()));
      return false;
    }

    // Set the appropriate button-loading flag
    if (action == InvitationRequestResponse.accept) {
      emit(
        state.copyWith(
          isAcceptingInvitation: true,
          joinStatus: RequestStatus.loading,
          clearErrorMessage: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isRejectingInvitation: true,
          joinStatus: RequestStatus.loading,
          clearErrorMessage: true,
        ),
      );
    }

    final Either<ApiException, void> result =
        invitation.type == InvitationType.userToSalon
        ? await salonRepository.manageSalonInvitation(
            invitationId: invitation.id ?? '',
            action: action,
          )
        : await salonRepository.manageUserInvitation(
            invitationId: invitation.id ?? '',
            action: action,
          );

    bool success = false;

    result.fold(
      (ApiException error) {
        // Clear per-button loading and surface error
        emit(
          state.copyWith(
            isAcceptingInvitation: false,
            isRejectingInvitation: false,
            joinStatus: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
        success = false;
      },
      (_) async {
        // Clear per-button loading and set success, then refresh and clear pending
        emit(
          state.copyWith(
            isAcceptingInvitation: false,
            isRejectingInvitation: false,
            joinStatus: RequestStatus.success,
            pendingInvitationResponse: null,
          ),
        );
        success = true;

        // Refresh invitations list
        Future.wait(<Future<void>>[loadBranches(), _fetchInvitations()]);
      },
    );

    // Reset joinStatus to initial after handling so UI transitions properly
    if (success) {
      Future.microtask(
        () => emit(state.copyWith(joinStatus: RequestStatus.initial)),
      );
    }

    return success;
  }

  /// Clear any pending invitation response (e.g., when the sheet is dismissed)
  void clearPendingInvitationResponse() {
    if (state.pendingInvitationResponse == null) {
      return;
    }
    emit(state.copyWith(pendingInvitationResponse: null));
  }

  /// Fetch both salon and user invitations on initialization
  Future<void> _fetchInvitations() async {
    try {
      // Run both requests in parallel
      final List<Either<ApiException, List<InvitationRequest>>> results =
          await Future.wait(
            <Future<Either<ApiException, List<InvitationRequest>>>>[
              salonRepository.getSalonInvitations(),
              salonRepository.getUserInvitations(),
            ],
          );

      final Either<ApiException, List<InvitationRequest>>
      salonInvitationsResult = results[0];
      final Either<ApiException, List<InvitationRequest>>
      userInvitationsResult = results[1];

      final List<InvitationRequest> salonInvitations = salonInvitationsResult
          .fold(
            (_) => <InvitationRequest>[],
            (List<InvitationRequest> invitations) => invitations,
          );

      final List<InvitationRequest> userInvitations = userInvitationsResult
          .fold(
            (_) => <InvitationRequest>[],
            (List<InvitationRequest> invitations) => invitations,
          );

      // Only emit if there are invitations
      logger.i(
        'Fetched ${salonInvitations.length} salon invitations and '
        '${userInvitations.length} user invitations',
      );
      if (salonInvitations.isNotEmpty || userInvitations.isNotEmpty) {
        emit(
          state.copyWith(
            salonInvitations: salonInvitations,
            userInvitations: userInvitations,
            hasNewInvitations: true,
          ),
        );
      }
    } catch (_) {
      // Non-fatal: ignore unexpected errors to avoid breaking the branches screen
    }
  }

  /// Mark invitations as shown (called after toasts are displayed)
  void markInvitationsShown() {
    emit(state.copyWith(hasNewInvitations: false));
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
