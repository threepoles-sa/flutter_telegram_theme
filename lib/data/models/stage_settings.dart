import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/stage_settings.freezed.dart';

part 'stage_settings.g.dart';

@freezed
class StageSettings with _$StageSettings {
  const factory StageSettings({
    @Default(<String, double>{}) Map<String, double> countriesTax,
  }) = _StageSettings;

  factory StageSettings.fromJson(Map<String, Object?> json) =>
      _$StageSettingsFromJson(json);
}
