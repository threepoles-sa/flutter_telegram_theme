part of 'home_cubit.dart';

class HomeState extends Equatable {
  final User? user;
  final double profileCompletion;
  final String? profileBadgeText;
  final List<String> promoBanners;
  final List<HomeSummaryItem> summaryItems;
  final List<List<double>> performanceSeries;
  final List<RevenueUserData> revenueUsers;
  final int unreadMessagesCount;
  final List<HomeAppointmentItem> upcomingAppointments;
  final FinancialSummary? financialSummary;
  final bool isLoadingSummary;
  final QuickDateFilter revenueQuickFilter;
  final int? focusedRevenueUserIndex;
  final bool isLoadingRevenueData;

  const HomeState({
    this.user,
    this.profileCompletion = 0.8,
    this.profileBadgeText,
    this.promoBanners = const <String>[],
    this.summaryItems = const <HomeSummaryItem>[],
    this.performanceSeries = const <List<double>>[],
    this.revenueUsers = const <RevenueUserData>[],
    this.unreadMessagesCount = 0,
    this.upcomingAppointments = const <HomeAppointmentItem>[],
    this.financialSummary,
    this.isLoadingSummary = false,
    this.revenueQuickFilter = QuickDateFilter.currentWeek,
    this.focusedRevenueUserIndex,
    this.isLoadingRevenueData = false,
  });

  HomeState copyWith({
    User? user,
    double? profileCompletion,
    String? profileBadgeText,
    List<String>? promoBanners,
    List<HomeSummaryItem>? summaryItems,
    List<List<double>>? performanceSeries,
    List<RevenueUserData>? revenueUsers,
    int? unreadMessagesCount,
    List<HomeAppointmentItem>? upcomingAppointments,
    FinancialSummary? financialSummary,
    bool? isLoadingSummary,
    QuickDateFilter? revenueQuickFilter,
    bool clearFocusedRevenueUserIndex = false,
    int? focusedRevenueUserIndex,
    bool? isLoadingRevenueData,
  }) => HomeState(
    user: user ?? this.user,
    profileCompletion: profileCompletion ?? this.profileCompletion,
    profileBadgeText: profileBadgeText ?? this.profileBadgeText,
    promoBanners: promoBanners ?? this.promoBanners,
    summaryItems: summaryItems ?? this.summaryItems,
    performanceSeries: performanceSeries ?? this.performanceSeries,
    revenueUsers: revenueUsers ?? this.revenueUsers,
    unreadMessagesCount: unreadMessagesCount ?? this.unreadMessagesCount,
    upcomingAppointments: upcomingAppointments ?? this.upcomingAppointments,
    financialSummary: financialSummary ?? this.financialSummary,
    isLoadingSummary: isLoadingSummary ?? this.isLoadingSummary,
    revenueQuickFilter: revenueQuickFilter ?? this.revenueQuickFilter,
    focusedRevenueUserIndex:
    clearFocusedRevenueUserIndex ? null :
        focusedRevenueUserIndex ?? this.focusedRevenueUserIndex,
    isLoadingRevenueData: isLoadingRevenueData ?? this.isLoadingRevenueData,
  );

  @override
  List<Object?> get props => <Object?>[
    user,
    profileCompletion,
    profileBadgeText,
    promoBanners,
    summaryItems,
    performanceSeries,
    revenueUsers,
    unreadMessagesCount,
    upcomingAppointments,
    financialSummary,
    isLoadingSummary,
    revenueQuickFilter,
    focusedRevenueUserIndex,
    isLoadingRevenueData,
  ];
}

class HomeSummaryItem extends Equatable {
  final String titleKey;
  final String value;

  /// Asset path for the icon (use `AppStrings` constants).
  final String icon;

  const HomeSummaryItem({
    required this.titleKey,
    required this.value,
    required this.icon,
  });

  @override
  List<Object?> get props => <Object?>[titleKey, value, icon];
}

class HomeAppointmentItem extends Equatable {
  final String name;
  final String timeLabel;
  final String dayKey;
  final String? avatarAsset;

  const HomeAppointmentItem({
    required this.name,
    required this.timeLabel,
    required this.dayKey,
    this.avatarAsset,
  });

  @override
  List<Object?> get props => <Object?>[name, timeLabel, dayKey, avatarAsset];
}

class RevenuePoint extends Equatable {
  final DateTime time;
  final double value;

  const RevenuePoint({required this.time, required this.value});

  @override
  List<Object?> get props => <Object?>[time, value];
}

class RevenueUserData extends Equatable {
  final String name;
  final List<RevenuePoint> series;
  final String? avatarUrl;

  const RevenueUserData({
    required this.name,
    required this.series,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => <Object?>[name, series, avatarUrl];
}
