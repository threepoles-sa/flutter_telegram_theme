import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/switch_account_settings.freezed.dart';

part 'switch_account_settings.g.dart';

@freezed
class SwitchAccountSettings with _$SwitchAccountSettings {
  const factory SwitchAccountSettings({
    required String mainAccountId,
    required bool isMainAccountSpecialist,
    required String? switchedAccountId,
  }) = _SwitchAccountSettings;

  factory SwitchAccountSettings.fromJson(Map<String, dynamic> json) =>
      _$SwitchAccountSettingsFromJson(json);
}
