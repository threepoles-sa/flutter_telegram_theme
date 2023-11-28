part of 'navigation_bloc.dart';

class NavigationBarState extends Equatable {
  final int currentPage;

  const NavigationBarState({
    required this.currentPage,
  });

  @override
  List<Object?> get props => <Object?>[currentPage];
}
