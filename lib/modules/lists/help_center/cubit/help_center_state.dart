part of 'help_center_cubit.dart';

final class HelpCenterState extends BaseState {
  /// The structure of the view.
  final List<WidgetData> jsonWidgets;
  final String? errorMessage;

  const HelpCenterState({
    this.jsonWidgets = const <WidgetData>[],
    this.errorMessage,
    super.status = RequestStatus.initial,
  });

  HelpCenterState copyWith({
    List<WidgetData>? jsonWidgets,
    RequestStatus? status,
    String? errorMessage,
  }) =>
      HelpCenterState(
        jsonWidgets: jsonWidgets ?? this.jsonWidgets,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => <Object?>[jsonWidgets, status, errorMessage];
}
