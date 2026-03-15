import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_history_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_management_repository.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'lists_state.dart';

class ListsCubit extends Cubit<ListsState> {
  final UserRepository _userRepository;
  final SalonRepository _salonRepository;
  final AppServices _appServices;
  final EnvManagementService _envManagementService =
      EnvManagementService.instance;

  final GlobalKey specialistsKey = GlobalKey();
  final GlobalKey servicesKey = GlobalKey();
  final GlobalKey workingHoursKey = GlobalKey();

  ListsCubit({
    required User user,
    required Salon salon,
    required ApiBaseHelper apiBaseHelper,
  }) : _userRepository = UserRepository(
         userId: user.id,
         salonId: salon.id,
         apiBaseHelper: apiBaseHelper,
       ),
       _salonRepository = SalonRepository(
         userId: user.id,
         salonId: salon.id,
         apiBaseHelper: apiBaseHelper,
       ),
       _appServices = GetIt.I<AppServices>(),
       super(
         ListsState(
           user: EnvManagementService.instance.applyUser(user),
           salon: EnvManagementService.instance.applySalon(salon),
           isSpecialistsCompleted:
               EnvManagementService.instance
                   .applySalon(salon)
                   .specialists
                   .length >
               1,
           isServicesCompleted: EnvManagementService.instance
               .applySalon(salon)
               .services
               .isNotEmpty,
           isWorkingHoursCompleted: EnvManagementService.instance
               .applySalon(salon)
               .weekDays
               .isNotEmpty,
         ),
       ) {
    init();
  }

  Future<void> init() async {
    loadCurrentOrganizationBranches();
    fetchAppVersion();
    _checkSalonPaymentStatus();
    _checkTrialAvailability();
  }

  Future<void> loadCurrentOrganizationBranches() async {
    emit(
      state.copyWith(
        branchesRequestStatus: RequestStatus.loading,
        clearBranchesErrorMessage: true,
      ),
    );

    final Either<ApiException, List<Organization>> result =
        await _salonRepository.getOrganizations();

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            branchesRequestStatus: RequestStatus.failure,
            branchesErrorMessage: error.message,
          ),
        );
      },
      (List<Organization> organizations) {
        emit(
          state.copyWith(
            branchesRequestStatus: RequestStatus.success,
            organizations: organizations,
          ),
        );
      },
    );
  }

  Future<bool> selectBranchFromSheet(Salon branch) async {
    emit(
      state.copyWith(
        branchesRequestStatus: RequestStatus.loading,
        clearBranchesErrorMessage: true,
      ),
    );

    try {
      final String branchId = branch.id ?? '';
      if (branchId.isEmpty) {
        emit(
          state.copyWith(
            branchesRequestStatus: RequestStatus.failure,
            branchesErrorMessage: 'Invalid branch id',
          ),
        );
        return false;
      }

      final Either<ApiException, void> switchResult = await _salonRepository
          .selectActiveSalon(salonId: branchId);

      if (switchResult.isLeft()) {
        final ApiException error = switchResult.swap().getOrElse(
          () => UnknownException(message: 'Failed to switch branch'),
        );
        emit(
          state.copyWith(
            branchesRequestStatus: RequestStatus.failure,
            branchesErrorMessage: error.message,
          ),
        );
        return false;
      }

      // Update header immediately so in-flight requests use the selected branch
      try {
        await GetIt.I<AppServices>().setActiveSalonId(branchId);
      } catch (_) {
        // defensive: ignore if AppServices not available
      }

      final Either<ApiException, Tuple2<Salon?, User>> refreshedResult =
          await _appServices.requestCurrentUser();

      final Tuple2<Salon?, User>? refreshedData = refreshedResult.fold(
        (_) => null,
        (Tuple2<Salon?, User> value) => value,
      );

      final Salon effectiveSalon = refreshedData?.value1 ?? branch;
      final User effectiveUser = refreshedData?.value2 ?? state.user;

      // If the server returned null salon (race condition / API hiccup after
      // selectActiveSalon), restore in-memory salon to avoid auth-guard redirect.
      if (refreshedData == null || refreshedData.value1 == null) {
        await _appServices.updateSalon(branch);
      }

      emit(
        state.copyWith(
          user: effectiveUser,
          salon: effectiveSalon,
          branchesRequestStatus: RequestStatus.success,
        ),
      );
      await _checkTrialAvailability(salonId: effectiveSalon.id);
      return true;
    } catch (error) {
      emit(
        state.copyWith(
          branchesRequestStatus: RequestStatus.failure,
          branchesErrorMessage: error.toString(),
        ),
      );
      return false;
    }
  }

  Future<void> _checkSalonPaymentStatus() async {
    final bool hasPermission = PermissionHelper.hasPermission(
      PermissionKey.manageSubscription,
    );

    if (!hasPermission) {
      emit(state.copyWith(showPaymentIssuesBanner: false));
      return;
    }

    // Try to obtain the most up-to-date subscription info from the server.
    Subscription? latestRemoteSubscription;
    try {
      final SubscriptionManagementRepository repo =
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            salonId: state.salon.id,
            userId: state.user.id,
          );

      final Either<ApiException, Subscription?> curRes = await repo
          .getCurrentSubscription();
      curRes.fold((_) {}, (Subscription? s) => latestRemoteSubscription = s);

      // If we didn't get a current subscription, try fetching recent history
      if (latestRemoteSubscription == null) {
        final Either<ApiException, SubscriptionHistory> histRes = await repo
            .getSubscriptionHistory(page: 1, perPage: 1);
        histRes.fold((_) {}, (SubscriptionHistory h) {
          if (h.items.isNotEmpty) latestRemoteSubscription = h.items.first;
        });
      }
    } catch (e) {
      // Swallow errors and fall back to local salon data
    }

    // Determine which subscription record to use: prefer remote, else fall back to salon.subscription
    DateTime? endDate;
    bool statusExpired = false;

    if (latestRemoteSubscription != null) {
      statusExpired = latestRemoteSubscription!.status.isExpired;
      endDate = latestRemoteSubscription!.endDate?.toLocal();
    } else if (state.salon.subscription != null) {
      final SubscriptionRecord local = state.salon.subscription!;
      endDate = local.endDate.toLocal();
    }

    final DateTime now = DateTime.now();

    final bool isSubscriptionExpiredOrExpiringSoon = (() {
      if (statusExpired) return true;
      if (endDate == null) return false;

      if (endDate.isBefore(now)) return true;

      final int daysUntilExpiry = endDate.difference(now).inDays;
      final bool isExpiringSoon = daysUntilExpiry >= 0 && daysUntilExpiry <= 3;
      return isExpiringSoon;
    })();

    emit(
      state.copyWith(
        showPaymentIssuesBanner:
            hasPermission && isSubscriptionExpiredOrExpiringSoon,
      ),
    );
  }

  void markPaymentIssuesBannerAsSeen() {
    emit(state.copyWith(showPaymentIssuesBanner: false));
  }

  bool centerSalonSettingsOnOpen = false;

  void requestCenterOnSalonSettingsOpen() {
    centerSalonSettingsOnOpen = true;
  }

  /// Update user
  void updateUser(User user) =>
      emit(state.copyWith(user: _envManagementService.applyUser(user)));

  /// Update salon
  void updateSalon(Salon salon) {
    final Salon updatedSalon = _envManagementService.applySalon(salon);
    emit(state.copyWith(salon: updatedSalon));
    _checkSalonPaymentStatus();
    _checkTrialAvailability(salonId: updatedSalon.id);
  }

  /// Update setup statuses for specialists, services and working hours
  void checkSalonSetupStatus({
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
  }) => emit(
    state.copyWith(
      isSpecialistsCompleted: isSpecialistsCompleted,
      isServicesCompleted: isServicesCompleted,
      isWorkingHoursCompleted: isWorkingHoursCompleted,
    ),
  );

  Future<void> refreshUserData() async {
    emit(state.copyWith(userDataRequestStatus: RequestStatus.loading));
    return _userRepository.getCurrentUser().then(
      (Either<ApiException, Tuple2<Salon?, User>> value) => value.fold(
        (ApiException l) async {
          emit(state.copyWith(userDataRequestStatus: RequestStatus.failure));
        },
        (Tuple2<Salon?, User> r) {
          final Salon salon = r.value1 ?? state.salon;
          final User user = r.value2;

          emit(
            state.copyWith(
              user: user,
              salon: salon,
              userDataRequestStatus: RequestStatus.success,
            ),
          );
          _checkSalonPaymentStatus();
          _checkTrialAvailability(salonId: salon.id);
        },
      ),
    );
  }

  Future<void> _checkTrialAvailability({String? salonId}) async {
    try {
      final SubscriptionManagementRepository repo =
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            salonId: state.salon.id,
            userId: state.user.id,
          );

      final Either<ApiException, bool> result = await repo.isTrialAvailable(
        salonId: salonId ?? state.salon.id,
      );

      result.fold(
        (ApiException _) => emit(state.copyWith(canGetTrial: false)),
        (bool available) => emit(state.copyWith(canGetTrial: available)),
      );
    } catch (_) {
      emit(state.copyWith(canGetTrial: false));
    }
  }

  Future<void> fetchAppVersion() => PackageInfo.fromPlatform()
      .then((PackageInfo packageInfo) {
        String appVersion = packageInfo.version;
        if (flavor.isNotProduction) {
          appVersion += ' + (${packageInfo.buildNumber})';
        }
        emit(state.copyWith(appVersion: appVersion));
      })
      .catchError((error) {
        // Handle error if needed
        logger.e('Error fetching app version: $error');
      });

  void scrollToIncompleteSetup({bool center = false}) {
    final double alignment = center ? 0.5 : 0.25;
    final Duration duration = const Duration(milliseconds: 400);
    final Curve curve = Curves.easeInOut;

    if (!state.isSpecialistsCompleted &&
        specialistsKey.currentContext != null) {
      Scrollable.ensureVisible(
        specialistsKey.currentContext!,
        duration: duration,
        alignment: alignment,
        curve: curve,
      );
    } else if (!state.isServicesCompleted &&
        servicesKey.currentContext != null) {
      Scrollable.ensureVisible(
        servicesKey.currentContext!,
        duration: duration,
        alignment: alignment,
        curve: curve,
      );
    } else if (!state.isWorkingHoursCompleted &&
        workingHoursKey.currentContext != null) {
      Scrollable.ensureVisible(
        workingHoursKey.currentContext!,
        duration: duration,
        alignment: alignment,
        curve: curve,
      );
    }
  }

  @override
  Future<void> close() {
    // Unregister the cubit from GetIt if it was registered
    if (GetIt.I.isRegistered<ListsCubit>()) {
      GetIt.I.unregister<ListsCubit>();
    }

    return super.close();
  }
}
