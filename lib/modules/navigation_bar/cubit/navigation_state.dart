part of 'navigation_cubit.dart';

class NavigationState extends Equatable {
  final int currentPage;
  final bool isSpecialistsCompleted;
  final bool isServicesCompleted;
  final bool isWorkingHoursCompleted;
  final User user;

  const NavigationState({
    required this.currentPage,
    required this.user,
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
    bool clearSalon = false,
  }) => NavigationState(
    currentPage: currentPage ?? this.currentPage,
    isSpecialistsCompleted:
        isSpecialistsCompleted ?? this.isSpecialistsCompleted,
    isServicesCompleted: isServicesCompleted ?? this.isServicesCompleted,
    isWorkingHoursCompleted:
        isWorkingHoursCompleted ?? this.isWorkingHoursCompleted,
    user: user ?? this.user,
  );

  @override
  List<Object?> get props => <Object?>[
    currentPage,
    isSpecialistsCompleted,
    isServicesCompleted,
    isWorkingHoursCompleted,
    user,
  ];
}
