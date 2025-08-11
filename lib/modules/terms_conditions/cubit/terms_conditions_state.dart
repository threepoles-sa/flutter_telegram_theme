part of 'terms_conditions_cubit.dart';

final class TermsConditionsState extends BaseState {
  final List<WidgetData> jsonWidgets;
  final String? errorMessage;

  const TermsConditionsState({
    this.jsonWidgets = const <WidgetData>[],
    this.errorMessage,
    super.status = RequestStatus.initial,
  });

  TermsConditionsState copyWith({
    List<WidgetData>? jsonWidgets,
    RequestStatus? status,
    String? errorMessage,
  }) =>
      TermsConditionsState(
        jsonWidgets: jsonWidgets ?? this.jsonWidgets,
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => <Object?>[jsonWidgets, status, errorMessage];
}
