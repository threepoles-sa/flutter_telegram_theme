import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/filter_section_model.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/status_tile.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';

class StatusFilterSection {
  static FilterSection create({
    required List<ElementStatus> reservationStatus,
    required void Function(void Function()) setState,
  }) => FilterSection(
    id: LocaleKeys.reservation_status,
    title: LocaleKeys.reservation_status.tr(),
    builder: () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        StatusTile(
          title: LocaleKeys.uncompleted.tr(),
          isSelected: reservationStatus.contains(ElementStatus.active),
          onChanged: (bool selected) => setState(() {
            reservationStatus.onSelect(ElementStatus.active);
          }),
        ),
        StatusTile(
          title: LocaleKeys.completed.tr(),
          isSelected: reservationStatus.contains(ElementStatus.completed),
          onChanged: (bool selected) => setState(() {
            reservationStatus.onSelect(ElementStatus.completed);
          }),
        ),
        StatusTile(
          title: LocaleKeys.cancelled.tr(),
          isSelected: reservationStatus.contains(ElementStatus.canceled),
          onChanged: (bool selected) => setState(() {
            reservationStatus.onSelect(ElementStatus.canceled);
          }),
        ),
      ],
    ),
  );
}
