part of 'navigation_bloc.dart';

abstract class NavigationBarEvent extends Equatable {}

class NavigateToPageEvent extends NavigationBarEvent {
  final int page;

  NavigateToPageEvent({
    required this.page,
  });

  @override
  List<Object?> get props => <Object?>[
        page,
      ];
}
