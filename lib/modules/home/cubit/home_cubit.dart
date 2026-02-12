import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/models/promo_resource.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/widgets/purchases_quick_filter.dart'
    show QuickDateFilter;
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  // Initialize repository
  final AppServices appServices = GetIt.I<AppServices>();
  late final ReportRepository _reportRepository = ReportRepository(
    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
    salonId: appServices.salon?.id ?? '',
    userId: appServices.user?.id ?? '',
  );
  late final ReservationRepository _reservationRepository =
      ReservationRepository(
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
        salonId: appServices.salon?.id ?? '',
        userId: appServices.user?.id ?? '',
      );

  late final UserRepository _userRepository = UserRepository(
    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
    salonId: appServices.salon?.id ?? '',
    userId: appServices.user?.id ?? '',
  );

  late final ServicesRepository _servicesRepository = ServicesRepository(
    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
    salonId: appServices.salon?.id ?? '',
    userId: appServices.user?.id ?? '',
  );

  HomeCubit() : super(const HomeState());

  Future<void> loadHome() async {
    // Load financial summary
    _loadFinancialSummary();
    // Load revenue data with default 7-day filter
    loadRevenueData();
    // Load purchases data with default 7-day filter
    loadPurchasesData();
    // Load upcoming appointments
    loadUpcomingAppointments();
    // Load promo banners from Firebase Remote Config
    _loadPromoBanners();

    // 1- Load user data from AppService
    try {
      final User? user = GetIt.I<AppServices>().user;

      emit(
        state.copyWith(
          user: user,
          profileCompletion: 0.8,
          summaryItems: <HomeSummaryItem>[
            const HomeSummaryItem(
              titleKey: LocaleKeys.appointments,
              value: '700',
              icon: AppStrings.calendarIcon,
            ),
            const HomeSummaryItem(
              titleKey: LocaleKeys.bookings,
              value: '200',
              icon: AppStrings.packageReceiveIcon,
            ),
            const HomeSummaryItem(
              titleKey: LocaleKeys.clients,
              value: '1902',
              icon: AppStrings.peopleIcon,
            ),
            const HomeSummaryItem(
              titleKey: LocaleKeys.total_revenue,
              value: '20',
              icon: AppStrings.sarIcon,
            ),
          ],
          performanceSeries: const <List<double>>[
            <double>[5, 7, 9, 12, 10, 8],
            <double>[3, 6, 8, 11, 9, 7],
            <double>[6, 8, 7, 10, 12, 9],
          ],
          unreadMessagesCount: 2,
        ),
      );
    } catch (e) {
      logger.e('Failed to load user data for home screen', error: e);
    }
  }

  /// Load financial summary for the dashboard
  Future<void> loadFinancialSummary() async {
    await _loadFinancialSummary();
  }

  Future<void> _loadFinancialSummary() async {
    emit(state.copyWith(isLoadingSummary: true));

    final Either<ApiException, FinancialSummary> result =
        await _reportRepository.getFinancialSummary();

    result.fold(
      (ApiException failure) {
        // On error, set loading to false and keep summary as null
        emit(state.copyWith(isLoadingSummary: false));
      },
      (FinancialSummary summary) {
        emit(
          state.copyWith(financialSummary: summary, isLoadingSummary: false),
        );
      },
    );
  }

  /// Set quick filter applied to revenue chart and reload data
  void setRevenueQuickFilter(QuickDateFilter filter) {
    emit(state.copyWith(revenueQuickFilter: filter));
    loadRevenueData();
  }

  /// Set quick filter applied to purchases chart and reload data
  void setPurchasesQuickFilter(QuickDateFilter filter) {
    emit(state.copyWith(purchasesQuickFilter: filter));
    loadPurchasesData();
  }

  /// Set focused revenue user index for highlighting
  void setFocusedRevenueUserIndex(int? index) {
    emit(state.copyWith(focusedRevenueUserIndex: index));
  }

  /// Set focused purchases user index for highlighting
  void setFocusedPurchasesUserIndex(int? index) {
    emit(state.copyWith(focusedPurchasesUserIndex: index));
  }

  /// Load revenue data based on current filter
  Future<void> loadRevenueData() async {
    emit(
      state.copyWith(
        isLoadingRevenueData: true,
        clearFocusedRevenueUserIndex: true,
      ),
    );

    try {
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);

      // Calculate date range based on filter
      final DateTime startDate =
          state.revenueQuickFilter == QuickDateFilter.currentWeek
          ? today.subtract(const Duration(days: 6))
          : DateTime(today.year, today.month, 1); // start of current month
      final DateTime endDate = today;

      // Build daily ranges for the selected filter (7-day or month-to-date)
      final List<DateTimeRange> ranges = <DateTimeRange>[];
      final int dayCount = endDate.difference(startDate).inDays + 1;
      for (int i = 0; i < dayCount; i++) {
        final DateTime d = startDate.add(Duration(days: i));
        ranges.add(DateTimeRange(start: d, end: d));
      }

      // Make parallel requests (one request per range)
      final List<Either<ApiException, List<FinancialReport>>> results =
          await Future.wait(
            ranges.map(
              (DateTimeRange r) => _reportRepository.getUsersGeneralReports(
                startDate: r.start,
                endDate: r.end,
              ),
            ),
          );

      // Aggregate results by user
      final Map<String, List<RevenuePoint>> userDataMap =
          <String, List<RevenuePoint>>{};
      final Map<String, String> userAvatars = <String, String>{};

      for (int i = 0; i < results.length; i++) {
        final Either<ApiException, List<FinancialReport>> result = results[i];
        final DateTime pointTime =
            ranges[i].start; // use range start as x-value (day or week start)

        result.fold(
          (ApiException _) {}, // Skip failed requests
          (List<FinancialReport> reports) {
            for (final FinancialReport report in reports) {
              // TODO: Uncomment after BE fix roles error
              // Skip if user data is missing or if user is not a specialist
              // if (report.user == null ||
              //     !report.user!.roles.contains(UserRole.specialist)) {
              //   continue;
              // }

              final String userName = report.user?.name ?? 'Unknown';
              final double income = report.totalIncome ?? 0.0;

              if (!userDataMap.containsKey(userName)) {
                userDataMap[userName] = <RevenuePoint>[];
                userAvatars[userName] = report.user?.imgUrl ?? '';
              }

              userDataMap[userName]!.add(
                RevenuePoint(time: pointTime, value: income),
              );
            }
          },
        );
      }

      // Convert to RevenueUserData list
      final List<RevenueUserData> revenueUsers = userDataMap.entries
          .map(
            (MapEntry<String, List<RevenuePoint>> entry) => RevenueUserData(
              name: entry.key,
              series: entry.value,
              avatarUrl: userAvatars[entry.key],
            ),
          )
          .toList();

      if (revenueUsers.length == 1) {
        emit(
          state.copyWith(
            revenueUsers: revenueUsers,
            isLoadingRevenueData: false,
            focusedRevenueUserIndex: 0,
          ),
        );
      } else {
        emit(
          state.copyWith(
            revenueUsers: revenueUsers,
            isLoadingRevenueData: false,
            clearFocusedRevenueUserIndex: true,
          ),
        );
      }
    } catch (e) {
      // On error, keep existing data and stop loading
      emit(state.copyWith(isLoadingRevenueData: false));
    }
  }

  /// Load purchases data based on current filter
  Future<void> loadPurchasesData() async {
    emit(
      state.copyWith(
        isLoadingPurchasesData: true,
        clearFocusedPurchasesUserIndex: true,
      ),
    );

    try {
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);

      // Home purchases quick filters:
      // - currentWeek => last 6 months (including current month)
      // - currentMonth => last 1 year (including current month)
      final int monthsCount =
          state.purchasesQuickFilter == QuickDateFilter.currentWeek ? 6 : 12;

      final DateTime startMonth = DateTime(
        today.year,
        today.month - (monthsCount - 1),
        1,
      );

      // Fetch month-by-month ranges.
      final List<DateTimeRange> ranges = <DateTimeRange>[];
      for (int i = 0; i < monthsCount; i++) {
        final DateTime monthStart = DateTime(
          startMonth.year,
          startMonth.month + i,
          1,
        );
        final DateTime monthEnd = DateTime(
          monthStart.year,
          monthStart.month + 1,
          0,
        );
        ranges.add(
          DateTimeRange(
            start: monthStart,
            end: monthEnd.isAfter(today) ? today : monthEnd,
          ),
        );
      }

      final List<Either<ApiException, List<FinancialReport>>> results =
          await Future.wait(
            ranges.map(
              (DateTimeRange r) => _reportRepository.getUsersPurchases(
                startDate: r.start,
                endDate: r.end,
              ),
            ),
          );

      final Map<String, List<RevenuePoint>> userDataMap =
          <String, List<RevenuePoint>>{};
      final Map<String, String> userAvatars = <String, String>{};

      for (int i = 0; i < results.length; i++) {
        final Either<ApiException, List<FinancialReport>> result = results[i];
        final DateTime pointTime = ranges[i].start;

        result.fold((ApiException _) {}, (List<FinancialReport> reports) {
          for (final FinancialReport report in reports) {
            final String userName = report.user?.name ?? 'Unknown';
            final double purchases = report.totalPurchases ?? 0.0;

            if (!userDataMap.containsKey(userName)) {
              userDataMap[userName] = <RevenuePoint>[];
              userAvatars[userName] = report.user?.imgUrl ?? '';
            }

            userDataMap[userName]!.add(
              RevenuePoint(time: pointTime, value: purchases),
            );
          }
        });
      }

      final List<RevenueUserData> purchasesUsers = userDataMap.entries
          .map(
            (MapEntry<String, List<RevenuePoint>> entry) => RevenueUserData(
              name: entry.key,
              series: entry.value,
              avatarUrl: userAvatars[entry.key],
            ),
          )
          .toList();

      if (purchasesUsers.length == 1) {
        emit(
          state.copyWith(
            purchasesUsers: purchasesUsers,
            isLoadingPurchasesData: false,
            focusedPurchasesUserIndex: 0,
          ),
        );
      } else {
        emit(
          state.copyWith(
            purchasesUsers: purchasesUsers,
            isLoadingPurchasesData: false,
            clearFocusedPurchasesUserIndex: true,
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(isLoadingPurchasesData: false));
    }
  }

  /// Load upcoming appointments from ReservationRepository
  Future<void> loadUpcomingAppointments() async {
    emit(state.copyWith(isLoadingAppointments: true));

    try {
      Future.wait([
        // Load available specialists
        fetchSpecialists(),
        // Load services and service packages
        fetchServicesAndPackages(),
      ]);
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime endOfDay = DateTime(
        now.year,
        now.month,
        now.day + 1,
        0,
        0,
        0,
      );

      // Create filter for pending (active) reservations today
      final FilterData filterData = FilterData(
        startDate: today,
        endDate: endOfDay,
        statuses: <ElementStatus>[ElementStatus.active],
        sortBy: SortBy.newest,
      );

      // Fetch reservations (pass empty lists for services and packages)
      final Either<ApiException, QueryList<Reservation>> result =
          await _reservationRepository.getReservations(
            services: state.allServices,
            servicesPackages: state.allServicesPackages,
            filterData: filterData,
          );

      result.fold(
        (ApiException failure) {
          // On error, keep existing appointments and stop loading
          emit(state.copyWith(isLoadingAppointments: false));
        },
        (QueryList<Reservation> queryList) {
          // Store raw reservations in state so UI can resolve specialists if needed
          emit(
            state.copyWith(
              upcomingAppointments: queryList.data,
              isLoadingAppointments: false,
            ),
          );
        },
      );
    } catch (e, st) {
      logger.e(
        'Failed to load upcoming appointments',
        error: e,
        stackTrace: st,
      );
      // On error, keep existing appointments and stop loading
      emit(state.copyWith(isLoadingAppointments: false));
    }
  }

  /// Fetch specialists (users with specialist role)
  Future<void> fetchSpecialists() async {
    try {
      final Either<ApiException, List<User>> result = await _userRepository
          .getFilteredUsers(
            statuses: <String>[ElementStatus.active.name],
            excludeOwnerUser: true,
            roles: <String>[UserRole.specialist.value],
          );

      result.fold(
        (ApiException l) => logger.e('Get specialists error: ${l.message}'),
        (List<User> r) => emit(state.copyWith(specialists: r)),
      );
    } catch (e, st) {
      logger.e('Failed to load specialists', error: e, stackTrace: st);
    }
  }

  /// Fetch services and packages and store them in state
  Future<void> fetchServicesAndPackages() async {
    try {
      final UserPreferences userPreferences =
          GetIt.I<UserSettingsCubit>().state.userPreferences;

      final Future<Either<ApiException, List<Service>>> servicesFut =
          _servicesRepository.getAllServices(
            userPreferences: userPreferences,
            onlyActive: true,
          );

      final Future<Either<ApiException, List<ServicesPackage>>> packagesFut =
          _servicesRepository.getAllServicesPackages(
            userPreferences: userPreferences,
            onlyActive: true,
          );

      final List results = await Future.wait(<Future<dynamic>>[
        servicesFut,
        packagesFut,
      ]);

      List<Service> services = <Service>[];
      List<ServicesPackage> packages = <ServicesPackage>[];

      final Either<ApiException, List<Service>> servicesResult =
          results[0] as Either<ApiException, List<Service>>;
      servicesResult.fold(
        (ApiException l) => logger.e('Failed to load services: ${l.message}'),
        (List<Service> r) => services = r,
      );

      final Either<ApiException, List<ServicesPackage>> packagesResult =
          results[1] as Either<ApiException, List<ServicesPackage>>;
      packagesResult.fold(
        (ApiException l) =>
            logger.e('Failed to load service packages: ${l.message}'),
        (List<ServicesPackage> r) => packages = r,
      );

      emit(
        state.copyWith(allServices: services, allServicesPackages: packages),
      );
    } catch (e, st) {
      logger.e('Failed to fetch services/packages', error: e, stackTrace: st);
    }
  }

  /// Load promo banners from Firebase Remote Config
  ///
  /// Firebase Remote Config should contain a JSON array with the following structure:
  /// ```json
  /// [
  ///   {
  ///     "path": "assets/images/promo1.png",
  ///     "actionType": "internal",
  ///     "actionValue": "/services",
  ///     "title": "View Services"
  ///   },
  ///   {
  ///     "path": "https://example.com/promo2.jpg",
  ///     "actionType": "external",
  ///     "actionValue": "https://example.com/offers",
  ///     "title": "Special Offers"
  ///   },
  ///   {
  ///     "path": "assets/images/promo3.png",
  ///     "actionType": "none"
  ///   }
  /// ]
  /// ```
  Future<List<PromoResource>> _loadPromoBanners() async {
    List<PromoResource> promoBanners = <PromoResource>[];
    try {
      final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
      final String jsonString = remoteConfig.getString(
        RemoteConfigKeys.promoBanners,
      );

      // Parse JSON array
      final dynamic decoded = jsonDecode(jsonString);
      if (decoded is! List) {
        logger.w('Invalid promo banners format in Remote Config');
        return <PromoResource>[];
      }

      promoBanners = decoded
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> json) {
            try {
              return PromoResource.fromJson(json);
            } catch (e) {
              logger.e('Failed to parse promo reso5urce: $e');
              return null;
            }
          })
          .whereType<PromoResource>()
          .toList();
      emit(state.copyWith(promoBanners: promoBanners));
      return promoBanners;
    } catch (e, st) {
      logger.e('Failed to load promo banners', error: e, stackTrace: st);
      Sentry.captureException(e, stackTrace: st);
      return <PromoResource>[];
    }
  }
}
