import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/models/reports/home_monthly_reports_chart_data.dart';
import 'package:salon_template/data/models/reports/users_salon_orders_totals_result.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/models/promo_resource.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/widgets/purchases_quick_filter.dart'
    show QuickDateFilter;
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_management_repository.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  static const String _homeReportsCacheBoxName = 'home_reports_cache_v1';
  static const String _financialSummaryPrefix = 'financial_summary';
  static const String _revenueDayPrefix = 'revenue_day_';
  static const String _revenueSalonDayPrefix = 'revenue_salon_day_';
  static const String _purchasesMonthPrefix = 'purchases_month_';
  static const String _incomeMonthPrefix = 'income_month_';

  // Returns a stable account namespace based on both salon and user ids
  // so cache keys remain isolated across account/salon switching.
  String get _currentAccountNamespace {
    final String userId = appServices.user?.id ?? 'anonymous';
    final String salonId = appServices.salon?.id ?? 'no_salon';
    return '$salonId::$userId';
  }

  // Initialize repository
  final AppServices appServices = GetIt.I<AppServices>();
  late ReportRepository _reportRepository;
  late ReservationRepository _reservationRepository;
  late UserRepository _userRepository;
  late ServicesRepository _servicesRepository;

  String? _activeAccountContextKey;
  Future<Box<dynamic>>? _homeReportsCacheBoxFuture;

  HomeCubit() : super(const HomeState()) {
    _activeAccountContextKey = _buildAccountContextKey();
    _rebuildRepositories();
  }

  String _buildAccountContextKey() => _currentAccountNamespace;

  void _rebuildRepositories() {
    final String salonId = appServices.salon?.id ?? '';
    final String userId = appServices.user?.id ?? '';

    _reportRepository = ReportRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: salonId,
      userId: userId,
    );
    _reservationRepository = ReservationRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: salonId,
      userId: userId,
    );
    _userRepository = UserRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: salonId,
      userId: userId,
    );
    _servicesRepository = ServicesRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: salonId,
      userId: userId,
    );
  }

  void _reloadModuleForAccountContext() {
    _homeReportsCacheBoxFuture = null;
    emit(const HomeState());
  }

  void _ensureActiveAccountContext() {
    final String nextKey = _buildAccountContextKey();
    if (_activeAccountContextKey == nextKey) {
      return;
    }

    _activeAccountContextKey = nextKey;
    _rebuildRepositories();
    _reloadModuleForAccountContext();
  }

  Future<void> loadHome() async {
    _ensureActiveAccountContext();

    // Load financial summary
    final Future<void> summaryFuture = _loadFinancialSummary();
    // Load revenue data with default 7-day filter
    final Future<void> revenueFuture = loadRevenueData();
    // Load purchases data with default 7-day filter
    final Future<void> monthlyFuture = loadMonthlyReportsData();
    // Load upcoming appointments
    final Future<void> upcomingFuture = loadUpcomingAppointments();
    // Load promo banners from Firebase Remote Config
    final Future<void> promoFuture = _loadPromoBanners().then((_) {});

    // Check trial availability for premium promo
    final Future<void> trialFuture = checkTrialAvailability();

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

    await Future.wait(<Future<void>>[
      summaryFuture,
      revenueFuture,
      monthlyFuture,
      upcomingFuture,
      promoFuture,
      trialFuture,
    ]);
  }

  /// Load financial summary for the dashboard
  Future<void> loadFinancialSummary() async {
    await _loadFinancialSummary();
  }

  Future<void> _loadFinancialSummary() async {
    _ensureActiveAccountContext();
    emit(state.copyWith(isLoadingSummary: true));

    FinancialSummary? cachedSummary;
    try {
      final Box<dynamic> cacheBox = await _openHomeReportsCacheBox();
      cachedSummary = _readCachedFinancialSummary(cacheBox);
      if (cachedSummary != null && state.financialSummary == null) {
        emit(
          state.copyWith(
            financialSummary: cachedSummary,
            isLoadingSummary: true,
          ),
        );
      }
    } catch (_) {}

    final Either<ApiException, FinancialSummary> result =
        await _reportRepository.getFinancialSummary();

    FinancialSummary? freshSummary;
    result.fold((ApiException _) {}, (FinancialSummary summary) {
      freshSummary = summary;
    });

    if (freshSummary != null) {
      try {
        final Box<dynamic> cacheBox = await _openHomeReportsCacheBox();
        await cacheBox.put(
          _financialSummaryCacheKey(),
          _financialSummaryCachePayload(freshSummary!),
        );
      } catch (_) {}

      emit(
        state.copyWith(financialSummary: freshSummary, isLoadingSummary: false),
      );
      return;
    }

    emit(
      state.copyWith(
        financialSummary: state.financialSummary ?? cachedSummary,
        isLoadingSummary: false,
      ),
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
    loadMonthlyReportsData();
  }

  /// Check whether free trial is available for the current user
  Future<void> checkTrialAvailability() async {
    _ensureActiveAccountContext();
    try {
      final SubscriptionManagementRepository repo =
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            salonId: appServices.salon?.id ?? '',
            userId: appServices.user?.id ?? '',
          );

      final Either<ApiException, bool> result = await repo.isTrialAvailable();
      result.fold(
        (ApiException _) => emit(state.copyWith(isTrialAvailable: false)),
        (bool available) => emit(state.copyWith(isTrialAvailable: available)),
      );
    } catch (e) {
      emit(state.copyWith(isTrialAvailable: false));
    }
  }

  /// Request a free trial for the current user
  Future<void> requestTrial() async {
    _ensureActiveAccountContext();
    emit(
      state.copyWith(
        trialRequestStatus: RequestStatus.loading,
        clearTrialRequestError: true,
      ),
    );
    try {
      final SubscriptionManagementRepository repo =
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            salonId: appServices.salon?.id ?? '',
            userId: appServices.user?.id ?? '',
          );

      final Either<ApiException, void> result = await repo.requestTrial();
      result.fold(
        (ApiException error) => emit(
          state.copyWith(
            trialRequestStatus: RequestStatus.failure,
            trialRequestError: error.message,
          ),
        ),
        (_) {
          emit(
            state.copyWith(
              trialRequestStatus: RequestStatus.success,
              isTrialAvailable: false,
              clearTrialRequestError: true,
            ),
          );
          _reloadTrialRelatedData();
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          trialRequestStatus: RequestStatus.failure,
          trialRequestError: e.toString(),
        ),
      );
    }
  }

  Future<void> _reloadTrialRelatedData() async {
    if (GetIt.I.isRegistered<AppServices>()) {
      try {
        await GetIt.I<AppServices>().requestCurrentUser();
      } catch (_) {}
    }

    if (GetIt.I.isRegistered<ListsCubit>()) {
      try {
        await GetIt.I<ListsCubit>().refreshUserData();
      } catch (_) {}
    }
  }

  /// Set focused revenue user index for highlighting
  void setFocusedRevenueUserIndex(int? index) {
    // Toggle behavior for multi-focus: null clears all, otherwise add/remove the index
    if (index == null) {
      emit(state.copyWith(focusedRevenueUserIndices: <int>[]));
      return;
    }

    final List<int> current = List<int>.from(state.focusedRevenueUserIndices);
    if (current.contains(index)) {
      current.remove(index);
    } else {
      current.add(index);
    }
    emit(state.copyWith(focusedRevenueUserIndices: current));
  }

  /// Set focused purchases user index for highlighting
  void setFocusedPurchasesUserIndex(int? index) {
    emit(state.copyWith(focusedPurchasesUserIndex: index));
  }

  /// Load revenue data based on current filter
  Future<void> loadRevenueData() async {
    _ensureActiveAccountContext();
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

      final Map<DateTime, List<FinancialReport>> reportsByDay =
          <DateTime, List<FinancialReport>>{};
      final Map<DateTime, double> salonIncomeByDay = <DateTime, double>{};
      bool exposeSalonFromApi = false;

      final Either<ApiException, UsersSalonOrdersTotalsResult>
      groupedTotalsResult = await _reportRepository.getUsersSalonOrdersTotals(
        startDate: startDate,
        endDate: endDate,
        groupBy: GroupBy.day,
      );

      groupedTotalsResult.fold((ApiException _) {}, (
        UsersSalonOrdersTotalsResult totals,
      ) {
        reportsByDay.addAll(totals.userReportsByDay);
        salonIncomeByDay.addAll(totals.salonIncomeByDay);
        exposeSalonFromApi =
            totals.userReportsByDay.isNotEmpty &&
            totals.salonIncomeByDay.isNotEmpty;
      });

      List<RevenueUserData> revenueUsers = _buildRevenueUsersFromDayReports(
        reportsByDay,
        salonIncomeByDay,
        exposeSalonFromApi: exposeSalonFromApi,
      );

      if (revenueUsers.length == 1) {
        emit(
          state.copyWith(
            revenueUsers: revenueUsers,
            isLoadingRevenueData: false,
            focusedRevenueUserIndices: <int>[0],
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

  /// Load purchases data for current year (month-by-month from January).
  Future<void> loadMonthlyReportsData() async {
    _ensureActiveAccountContext();
    emit(
      state.copyWith(
        isLoadingPurchasesData: true,
        clearFocusedPurchasesUserIndex: true,
      ),
    );

    try {
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);

      final Map<DateTime, double> purchasesByMonth = <DateTime, double>{};
      final Map<DateTime, double> revenueByMonth = <DateTime, double>{};

      final Either<ApiException, HomeMonthlyReportsChartData> chartResult =
          await _reportRepository.getHomeMonthlyReportsChartData(
            startDate: DateTime(today.year, 1, 1),
            endDate: today,
            groupBy: GroupBy.month,
          );

      chartResult.fold((ApiException _) {}, (HomeMonthlyReportsChartData data) {
        purchasesByMonth.addAll(data.purchasesByDate);
        revenueByMonth.addAll(data.revenueByDate);
      });

      final List<DateTime> monthPoints = <DateTime>{
        ...purchasesByMonth.keys,
        ...revenueByMonth.keys,
      }.toList()..sort((DateTime a, DateTime b) => a.compareTo(b));

      FinancialSummary? latestSummary = state.financialSummary;

      final List<RevenueUserData> purchasesUsers = _buildPurchasesUsers(
        monthPoints: monthPoints,
        purchasesByMonth: purchasesByMonth,
        incomeByMonth: revenueByMonth,
      );

      emit(
        state.copyWith(
          purchasesUsers: purchasesUsers,
          financialSummary: latestSummary,
          isLoadingSummary: false,
          isLoadingPurchasesData: false,
          clearFocusedPurchasesUserIndex: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingPurchasesData: false));
    }
  }

  /// Load upcoming appointments from ReservationRepository
  Future<void> loadUpcomingAppointments() async {
    _ensureActiveAccountContext();
    emit(state.copyWith(isLoadingAppointments: true));

    try {
      await Future.wait(<Future<void>>[
        // Load available specialists
        fetchSpecialists(),
        // Load services and service packages
        fetchServicesAndPackages(),
      ]);
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      // Include early next-day bookings up to 03:00 so late-night / early-morning
      // reservations (e.g. night shifts) are also shown on the dashboard.
      final DateTime endOfDay = DateTime(
        now.year,
        now.month,
        now.day + 1,
        3,
        0,
        0,
      );

      // Create filter for pending (active) reservations (today + next-day 03:00)
      final FilterData filterData = FilterData(
        startDate: today,
        endDate: endOfDay,
        statuses: <ElementStatus>[ElementStatus.active],
        sortBy: SortBy.oldest,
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

  Future<Box<dynamic>> _openHomeReportsCacheBox() {
    _homeReportsCacheBoxFuture ??= Hive.isBoxOpen(_homeReportsCacheBoxName)
        ? Future<Box<dynamic>>.value(
            Hive.box<dynamic>(_homeReportsCacheBoxName),
          )
        : Hive.openBox<dynamic>(_homeReportsCacheBoxName);
    return _homeReportsCacheBoxFuture!;
  }

  String _dateKey(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _revenueDayCacheKey(DateTime day) =>
      '${_currentAccountNamespace}_$_revenueDayPrefix${_dateKey(day)}';

  String _financialSummaryCacheKey() =>
      '${_currentAccountNamespace}_$_financialSummaryPrefix';

  String _revenueSalonDayCacheKey(DateTime day) =>
      '${_currentAccountNamespace}_$_revenueSalonDayPrefix${_dateKey(day)}';

  String _purchasesMonthCacheKey(DateTime month) =>
      '${_currentAccountNamespace}_$_purchasesMonthPrefix${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';

  String _incomeMonthCacheKey(DateTime month) =>
      '${_currentAccountNamespace}_$_incomeMonthPrefix${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';

  List<Map<String, dynamic>> _serializeReports(List<FinancialReport> reports) =>
      reports.map((FinancialReport report) {
        final User? user = report.user;
        return <String, dynamic>{
          'user': user == null
              ? null
              : <String, dynamic>{
                  'id': user.id,
                  'name': user.name,
                  'img': user.imgUrl,
                  'roles': user.roles
                      .map((UserRole role) => role.value)
                      .toList(),
                },
          'totalIncome': report.totalIncome,
          'totalPurchases': report.totalPurchases,
        };
      }).toList();

  List<FinancialReport>? _readCachedReportsForKey(
    Box<dynamic> box,
    String key,
  ) {
    final dynamic raw = box.get(key);
    if (raw is! Map) {
      return null;
    }
    final dynamic reportsRaw = raw['reports'];
    if (reportsRaw is! List) {
      return null;
    }

    final List<FinancialReport> reports = <FinancialReport>[];
    for (final dynamic entry in reportsRaw) {
      if (entry is! Map) {
        continue;
      }

      User? user;
      final dynamic userRaw = entry['user'];
      if (userRaw is Map) {
        final List<UserRole> roles = (userRaw['roles'] is List)
            ? (userRaw['roles'] as List)
                  .whereType<dynamic>()
                  .map((role) => UserRole.from(role.toString()))
                  .toList()
            : <UserRole>[];

        user = User(
          id: userRaw['id']?.toString(),
          name: userRaw['name']?.toString() ?? '',
          imgUrl: userRaw['img']?.toString(),
          roles: roles,
        );
      }

      final double? totalIncome = entry['totalIncome'] is num
          ? (entry['totalIncome'] as num).toDouble()
          : double.tryParse(entry['totalIncome']?.toString() ?? '');
      final double? totalPurchases = entry['totalPurchases'] is num
          ? (entry['totalPurchases'] as num).toDouble()
          : double.tryParse(entry['totalPurchases']?.toString() ?? '');

      reports.add(
        FinancialReport(
          user: user,
          totalIncome: totalIncome,
          totalPurchases: totalPurchases,
        ),
      );
    }

    return reports;
  }

  FinancialSummary? _readCachedFinancialSummary(Box<dynamic> box) {
    final dynamic raw = box.get(_financialSummaryCacheKey());
    if (raw is! Map) {
      return null;
    }

    final dynamic summaryRaw = raw['summary'];
    if (summaryRaw is! Map) {
      return null;
    }

    try {
      return FinancialSummary.fromJson(Map<String, dynamic>.from(summaryRaw));
    } catch (_) {
      return null;
    }
  }

  double? _readCachedAmountForKey(Box<dynamic> box, String key) {
    final dynamic raw = box.get(key);
    if (raw is! Map) {
      return null;
    }
    final dynamic amountRaw = raw['amount'];
    if (amountRaw is num) {
      return amountRaw.toDouble();
    }
    return double.tryParse(amountRaw?.toString() ?? '');
  }

  double _sumMonthAmount({
    required DateTime month,
    required Map<DateTime, double> groupedAmounts,
  }) {
    double sum = 0;
    for (final MapEntry<DateTime, double> entry in groupedAmounts.entries) {
      final DateTime key = entry.key;
      if (key.year == month.year && key.month == month.month) {
        sum += entry.value;
      }
    }
    return sum;
  }

  Map<String, dynamic> _reportsCachePayload(List<FinancialReport> reports) =>
      <String, dynamic>{
        'updatedAt': DateTime.now().toIso8601String(),
        'reports': _serializeReports(reports),
      };

  Map<String, dynamic> _amountCachePayload(double amount) => <String, dynamic>{
    'updatedAt': DateTime.now().toIso8601String(),
    'amount': amount,
  };

  Map<String, dynamic> _financialSummaryCachePayload(
    FinancialSummary summary,
  ) => <String, dynamic>{
    'updatedAt': DateTime.now().toIso8601String(),
    'summary': summary.toJson(),
  };

  FinancialReport _buildCurrentUserDailyReport(FinancialReport report) {
    final User? currentUser = appServices.user;

    return FinancialReport(
      user: currentUser,
      totalIncome: report.totalIncome,
      totalPurchases: report.totalPurchases,
    );
  }

  List<RevenueUserData> _buildRevenueUsersFromDayReports(
    Map<DateTime, List<FinancialReport>> reportsByDay,
    Map<DateTime, double> salonIncomeByDay, {
    // When true, expose salon-level series because upstream API provided
    // both users and salon totals for at least one requested day.
    bool exposeSalonFromApi = false,
  }) {
    final Map<String, List<RevenuePoint>> userDataMap =
        <String, List<RevenuePoint>>{};
    final Map<String, User> userObjects = <String, User>{};

    final List<DateTime> sortedDays = reportsByDay.keys.toList()
      ..sort((DateTime a, DateTime b) => a.compareTo(b));

    for (final DateTime day in sortedDays) {
      final List<FinancialReport> reports =
          reportsByDay[day] ?? const <FinancialReport>[];
      for (final FinancialReport report in reports) {
        final User? rUser = report.user;

        // Include specialists normally — additionally allow the current
        // user even if they are not a specialist when the report had to be built
        //
        // (covers the `getGeneralReport` fallback/permission case).
        if (rUser == null || !rUser.roles.contains(UserRole.specialist)) {
          continue;
        }

        final String userName = rUser.name;
        final double income = report.totalIncome ?? 0.0;

        if (!userDataMap.containsKey(userName)) {
          userDataMap[userName] = <RevenuePoint>[];
          userObjects[userName] = rUser;
        }

        userDataMap[userName]!.add(RevenuePoint(time: day, value: income));
      }
    }

    final List<RevenueUserData> users = userDataMap.entries
        .map(
          (MapEntry<String, List<RevenuePoint>> entry) => RevenueUserData(
            user: userObjects[entry.key]!,
            series: entry.value,
          ),
        )
        .toList();

    if (salonIncomeByDay.isNotEmpty) {
      // Expose salon-level daily series when either:
      //  - the API returned both users and salon totals for at least one day
      //    (exposeSalonFromApi == true), or
      //  - the current user is an admin (backwards-compatible).
      final bool isAdmin =
          appServices.user?.roles.any((UserRole r) => r.isAdmin) ?? false;
      final bool canShowSalon = exposeSalonFromApi || isAdmin;

      if (canShowSalon) {
        final List<DateTime> sortedSalonDays = salonIncomeByDay.keys.toList()
          ..sort((DateTime a, DateTime b) => a.compareTo(b));

        final List<RevenuePoint> salonSeries = sortedSalonDays
            .map(
              (DateTime day) =>
                  RevenuePoint(time: day, value: salonIncomeByDay[day] ?? 0),
            )
            .toList();

        users.add(
          RevenueUserData(
            user: User(
              name: appServices.salon?.name ?? LocaleKeys.salon.tr(),
              imgUrl: appServices.salon?.imagePath,
            ),
            series: salonSeries,
            isSalon: true,
          ),
        );
      }
    }

    return users;
  }

  List<RevenueUserData> _buildPurchasesUsers({
    required List<DateTime> monthPoints,
    required Map<DateTime, double> purchasesByMonth,
    required Map<DateTime, double> incomeByMonth,
  }) {
    final List<RevenuePoint> purchasesSeries = monthPoints
        .where((DateTime m) => purchasesByMonth.containsKey(m))
        .map((DateTime m) => RevenuePoint(time: m, value: purchasesByMonth[m]!))
        .toList();

    final List<RevenuePoint> monthlyIncomeSeries = monthPoints
        .where((DateTime m) => incomeByMonth.containsKey(m))
        .map((DateTime m) => RevenuePoint(time: m, value: incomeByMonth[m]!))
        .toList();

    return <RevenueUserData>[
      RevenueUserData(
        user: User(name: LocaleKeys.monthly_income.tr()),
        series: monthlyIncomeSeries,
      ),
      RevenueUserData(
        user: User(name: LocaleKeys.purchases.tr()),
        series: purchasesSeries,
      ),
    ];
  }
}
