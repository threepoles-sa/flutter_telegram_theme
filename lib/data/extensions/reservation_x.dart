import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';

extension ReservationX on Reservation {
  Color get badgeColor {
    switch (status) {
      case ElementStatus.active:
        return isLate() ? kRedColor : kBlueColor;
      case ElementStatus.completed:
        return kGreenColor;
      case ElementStatus.canceled:
        return kRed300;
      default:
        return kGreenColor;
    }
  }

  String get badgeString {
    switch (status) {
      case ElementStatus.active:
        return isLate() ? LocaleKeys.late.tr() : LocaleKeys.coming_up.tr();
      case ElementStatus.completed:
        return LocaleKeys.completed.tr();
      case ElementStatus.canceled:
        return LocaleKeys.cancelled.tr();
      default:
        return LocaleKeys.completed.tr();
    }
  }
}
