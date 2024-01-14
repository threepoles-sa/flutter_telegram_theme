part of 'navigation_cubit.dart';

class NavigationState extends Equatable {
  final int currentPage;

  const NavigationState({
    required this.currentPage,
  });

  NavigationState copyWith({
    int? currentPage,
    PageController? pageController,
  }) =>
      NavigationState(
        currentPage: currentPage ?? this.currentPage,
      );

  @override
  List<Object?> get props => <Object?>[currentPage];
}
