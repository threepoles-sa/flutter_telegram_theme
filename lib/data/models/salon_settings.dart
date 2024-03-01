import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';

part 'freezed/salon_settings.freezed.dart';

@freezed
class SalonSettings with _$SalonSettings {
  const factory SalonSettings({
    @Default(true) bool isAvailable,
    @Default(false) bool enableBookWithoutService,
    @Default(false) bool autoCheckTax,
    @Default(0) double tax,
    @Default(ServicesOrderOption.mostSelling)
    ServicesOrderOption servicesOrderOption,
  }) = _SalonSettings;

  const SalonSettings._();
}
