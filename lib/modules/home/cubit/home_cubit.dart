import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/widgets/purchases_quick_filter.dart'
    show QuickDateFilter;
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';

import 'package:three_poles_core_app/data/base/api_base.dart';
part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  // Initialize repository
  final AppServices appServices = GetIt.I<AppServices>();
  late final ReportRepository _reportRepository = ReportRepository(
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
    // 1- Load user data from AppService
    try {
      final User? user = GetIt.I<AppServices>().user;

      emit(
        state.copyWith(
          user: user,
          profileCompletion: 0.8,
          promoBanners: <String>[
            'assets/images/Shareek_Light.png',
            'assets/images/Shareek_Light1.png',
            'assets/images/Shareek_Dark.png',
          ],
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
          upcomingAppointments: const <HomeAppointmentItem>[
            HomeAppointmentItem(
              name: 'محمد سعد',
              timeLabel: '10:00',
              dayKey: LocaleKeys.today,
              avatarAsset: 'assets/images/person_placeholder.png',
            ),
            HomeAppointmentItem(
              name: 'سالم',
              timeLabel: '12:30',
              dayKey: LocaleKeys.today,
              avatarAsset: 'assets/images/person_placeholder.png',
            ),
            HomeAppointmentItem(
              name: 'سعيد',
              timeLabel: '15:00',
              dayKey: LocaleKeys.tomorrow,
              avatarAsset: 'assets/images/person_placeholder.png',
            ),
          ],
        ),
      );
    } catch (e) {
      // ignore errors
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

  /// Set focused revenue user index for highlighting
  void setFocusedRevenueUserIndex(int? index) {
    emit(state.copyWith(focusedRevenueUserIndex: index));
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
}
