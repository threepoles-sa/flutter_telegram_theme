part of 'home_cubit.dart';

class HomeState extends Equatable {
  final User? user;
  final double profileCompletion;
  final String? profileBadgeText;
  final List<String> promoBanners;
  final List<HomeSummaryItem> summaryItems;
  final List<List<double>> performanceSeries;
  final List<List<double>> revenueSeries;
  final int unreadMessagesCount;
  final List<HomeAppointmentItem> upcomingAppointments;

  const HomeState({
    this.user,
    this.profileCompletion = 0.8,
    this.profileBadgeText,
    this.promoBanners = const <String>[],
    this.summaryItems = const <HomeSummaryItem>[],
    this.performanceSeries = const <List<double>>[],
    this.revenueSeries = const <List<double>>[],
    this.unreadMessagesCount = 0,
    this.upcomingAppointments = const <HomeAppointmentItem>[],
  });

  HomeState copyWith({
    User? user,
    double? profileCompletion,
    String? profileBadgeText,
    List<String>? promoBanners,
    List<HomeSummaryItem>? summaryItems,
    List<List<double>>? performanceSeries,
    List<List<double>>? revenueSeries,
    int? unreadMessagesCount,
    List<HomeAppointmentItem>? upcomingAppointments,
  }) => HomeState(
    user: user ?? this.user,
    profileCompletion: profileCompletion ?? this.profileCompletion,
    profileBadgeText: profileBadgeText ?? this.profileBadgeText,
    promoBanners: promoBanners ?? this.promoBanners,
    summaryItems: summaryItems ?? this.summaryItems,
    performanceSeries: performanceSeries ?? this.performanceSeries,
    revenueSeries: revenueSeries ?? this.revenueSeries,
    unreadMessagesCount: unreadMessagesCount ?? this.unreadMessagesCount,
    upcomingAppointments: upcomingAppointments ?? this.upcomingAppointments,
  );

  @override
  List<Object?> get props => <Object?>[
    user,
    profileCompletion,
    profileBadgeText,
    promoBanners,
    summaryItems,
    performanceSeries,
    revenueSeries,
    unreadMessagesCount,
    upcomingAppointments,
  ];
}

class HomeSummaryItem extends Equatable {
  final String titleKey;
  final String value;
  final IconData icon;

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
