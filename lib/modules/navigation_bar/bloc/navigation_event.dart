abstract class NavigationBarEvent {}

class NavigateToPageEvent extends NavigationBarEvent {
  final int page;

  NavigateToPageEvent({required this.page});
}
