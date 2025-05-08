part of 'navigation_cubit.dart';

class NavigationState extends Equatable {
  final int currentPage;
  final bool isSpecialistsCompleted;
  final bool isServicesCompleted;
  final bool isWorkingHoursCompleted;
  final User user;
  final Salon salon;

  const NavigationState({
    required this.currentPage,
    required this.user,
    required this.salon,
    this.isSpecialistsCompleted = true,
    this.isServicesCompleted = true,
    this.isWorkingHoursCompleted = true,
  });

  NavigationState copyWith({
    int? currentPage,
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
    User? user,
    Salon? salon,
  }) =>
      NavigationState(
        currentPage: currentPage ?? this.currentPage,
        isSpecialistsCompleted:
            isSpecialistsCompleted ?? this.isSpecialistsCompleted,
        isServicesCompleted: isServicesCompleted ?? this.isServicesCompleted,
        isWorkingHoursCompleted:
            isWorkingHoursCompleted ?? this.isWorkingHoursCompleted,
        user: user ?? this.user,
        salon: salon ?? this.salon,
      );

  @override
  List<Object?> get props => <Object?>[
        currentPage,
        isSpecialistsCompleted,
        isServicesCompleted,
        isWorkingHoursCompleted,
        user,
        salon,
      ];
}
