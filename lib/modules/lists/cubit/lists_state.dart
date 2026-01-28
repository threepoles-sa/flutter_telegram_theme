part of 'lists_cubit.dart';

class ListsState extends Equatable {
  final Salon salon;
  final User user;

  final bool isSpecialistsCompleted;
  final bool isServicesCompleted;
  final bool isWorkingHoursCompleted;
  final String? appVersion;
  final bool showPaymentIssuesBanner;

  const ListsState({
    required this.salon,
    required this.user,
    this.isSpecialistsCompleted = false,
    this.isServicesCompleted = false,
    this.isWorkingHoursCompleted = false,
    this.showPaymentIssuesBanner = false,
    this.appVersion,
  });

  bool get isSalonSetupDone =>
      isSpecialistsCompleted && isServicesCompleted && isWorkingHoursCompleted;

  ListsState copyWith({
    Salon? salon,
    User? user,
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
    String? appVersion,
    bool? showPaymentIssuesBanner,
  }) => ListsState(
    salon: salon ?? this.salon,
    user: user ?? this.user,
    isSpecialistsCompleted:
        isSpecialistsCompleted ?? this.isSpecialistsCompleted,
    isServicesCompleted: isServicesCompleted ?? this.isServicesCompleted,
    isWorkingHoursCompleted:
        isWorkingHoursCompleted ?? this.isWorkingHoursCompleted,
    appVersion: appVersion ?? this.appVersion,
    showPaymentIssuesBanner:
        showPaymentIssuesBanner ?? this.showPaymentIssuesBanner,
  );

  @override
  List<Object?> get props => <Object?>[
    salon,
    user,
    isSalonSetupDone,
    isSpecialistsCompleted,
    isServicesCompleted,
    isWorkingHoursCompleted,
    appVersion,
    showPaymentIssuesBanner,
  ];
}
