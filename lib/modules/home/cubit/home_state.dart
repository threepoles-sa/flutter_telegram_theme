part of 'home_cubit.dart';

class HomeState extends Equatable {
  final User? user;
  final double profileCompletion;
  final String? profileBadgeText;
  final List<PromoResource> promoBanners;
  final List<HomeSummaryItem> summaryItems;
  final List<List<double>> performanceSeries;
  final List<RevenueUserData> revenueUsers;
  final int unreadMessagesCount;
  final List<Reservation> upcomingAppointments;
  final FinancialSummary? financialSummary;
  final bool isLoadingSummary;
  final QuickDateFilter revenueQuickFilter;
  final QuickDateFilter purchasesQuickFilter;
  final List<int> focusedRevenueUserIndices;
  final int? focusedPurchasesUserIndex;
  final bool isLoadingRevenueData;
  final bool isLoadingPurchasesData;
  final List<RevenueUserData> purchasesUsers;
  final bool isLoadingAppointments;
  final List<User> specialists;
  final List<Service> allServices;
  final List<ServicesPackage> allServicesPackages;

  // Premium / trial information
  final bool isTrialAvailable;
  final RequestStatus trialRequestStatus;
  final String? trialRequestError;

  const HomeState({
    this.user,
    this.profileCompletion = 0.8,
    this.profileBadgeText,
    this.promoBanners = const <PromoResource>[],
    this.summaryItems = const <HomeSummaryItem>[],
    this.performanceSeries = const <List<double>>[],
    this.revenueUsers = const <RevenueUserData>[],
    this.unreadMessagesCount = 0,
    this.upcomingAppointments = const <Reservation>[],
    this.financialSummary,
    this.isLoadingSummary = false,
    this.revenueQuickFilter = QuickDateFilter.currentWeek,
    this.purchasesQuickFilter = QuickDateFilter.currentWeek,
    this.focusedRevenueUserIndices = const <int>[],
    this.focusedPurchasesUserIndex,
    this.isLoadingRevenueData = false,
    this.isLoadingPurchasesData = false,
    this.purchasesUsers = const <RevenueUserData>[],
    this.isLoadingAppointments = false,
    this.specialists = const <User>[],
    this.allServices = const <Service>[],
    this.allServicesPackages = const <ServicesPackage>[],
    this.isTrialAvailable = false,
    this.trialRequestStatus = RequestStatus.initial,
    this.trialRequestError,
  });

  HomeState copyWith({
    User? user,
    double? profileCompletion,
    String? profileBadgeText,
    List<PromoResource>? promoBanners,
    List<HomeSummaryItem>? summaryItems,
    List<List<double>>? performanceSeries,
    List<RevenueUserData>? revenueUsers,
    int? unreadMessagesCount,
    List<Reservation>? upcomingAppointments,
    FinancialSummary? financialSummary,
    bool? isLoadingSummary,
    QuickDateFilter? revenueQuickFilter,
    QuickDateFilter? purchasesQuickFilter,
    bool clearFocusedRevenueUserIndex = false,
    bool clearFocusedPurchasesUserIndex = false,
    List<int>? focusedRevenueUserIndices,
    int? focusedPurchasesUserIndex,
    bool? isLoadingRevenueData,
    bool? isLoadingPurchasesData,
    List<RevenueUserData>? purchasesUsers,
    bool? isLoadingAppointments,
    List<User>? specialists,
    List<Service>? allServices,
    List<ServicesPackage>? allServicesPackages,
    bool? isTrialAvailable,
    RequestStatus? trialRequestStatus,
    String? trialRequestError,
    bool clearTrialRequestError = false,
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
    purchasesQuickFilter: purchasesQuickFilter ?? this.purchasesQuickFilter,
    focusedRevenueUserIndices: clearFocusedRevenueUserIndex
        ? <int>[]
        : focusedRevenueUserIndices ?? this.focusedRevenueUserIndices,
    focusedPurchasesUserIndex: clearFocusedPurchasesUserIndex
        ? null
        : focusedPurchasesUserIndex ?? this.focusedPurchasesUserIndex,
    isLoadingRevenueData: isLoadingRevenueData ?? this.isLoadingRevenueData,
    isLoadingPurchasesData:
        isLoadingPurchasesData ?? this.isLoadingPurchasesData,
    purchasesUsers: purchasesUsers ?? this.purchasesUsers,
    isLoadingAppointments: isLoadingAppointments ?? this.isLoadingAppointments,
    specialists: specialists ?? this.specialists,
    allServices: allServices ?? this.allServices,
    allServicesPackages: allServicesPackages ?? this.allServicesPackages,
    isTrialAvailable: isTrialAvailable ?? this.isTrialAvailable,
    trialRequestStatus: trialRequestStatus ?? this.trialRequestStatus,
    trialRequestError: clearTrialRequestError
        ? null
        : trialRequestError ?? this.trialRequestError,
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
    purchasesQuickFilter,
    focusedRevenueUserIndices,
    focusedPurchasesUserIndex,
    isLoadingAppointments,
    isLoadingRevenueData,
    isLoadingPurchasesData,
    purchasesUsers,
    specialists,
    allServices,
    allServicesPackages,
    isTrialAvailable,
    trialRequestStatus,
    trialRequestError,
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
  final bool isSalon;

  const RevenueUserData({
    required this.name,
    required this.series,
    this.avatarUrl,
    this.isSalon = false,
  });

  @override
  List<Object?> get props => <Object?>[name, series, avatarUrl, isSalon];
}
