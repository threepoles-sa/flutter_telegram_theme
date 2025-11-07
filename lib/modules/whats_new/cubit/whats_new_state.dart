import 'package:equatable/equatable.dart';
import 'package:dynamic_page/dynamic_page.dart';

class WhatsNewState extends Equatable {
  final bool isLoading;
  final List<WidgetData> widgets;
  final String? error;

  const WhatsNewState({
    required this.isLoading,
    required this.widgets,
    this.error,
  });

  factory WhatsNewState.initial() =>
      const WhatsNewState(isLoading: false, widgets: <WidgetData>[]);

  WhatsNewState copyWith({
    bool? isLoading,
    List<WidgetData>? widgets,
    String? error,
  }) {
    return WhatsNewState(
      isLoading: isLoading ?? this.isLoading,
      widgets: widgets ?? this.widgets,
      error: error,
    );
  }

  @override
  List<Object?> get props => [isLoading, widgets, error];
}
