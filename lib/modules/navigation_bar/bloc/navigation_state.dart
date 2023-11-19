import 'package:equatable/equatable.dart';

class NavigationBarState extends Equatable {
  final int currentPage;

  const NavigationBarState({
    required this.currentPage,
  });

  @override
  List<Object?> get props => [currentPage];
}
