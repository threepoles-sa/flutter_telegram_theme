import 'package:equatable/equatable.dart';

abstract class NavigationBarEvent extends Equatable {}

class NavigateToPageEvent extends NavigationBarEvent {
  final int page;

  NavigateToPageEvent({
    required this.page,
  });

  @override
  List<Object?> get props => [
        page,
      ];
}
