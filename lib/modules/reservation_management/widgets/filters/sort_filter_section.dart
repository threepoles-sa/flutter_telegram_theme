import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/filter_section_model.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/sort_tile.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';

class SortFilterSection {
  static FilterSection create({
    required SortBy? sortBy,
    required void Function(void Function()) setState,
  }) => FilterSection(
    id: LocaleKeys.sort,
    title: LocaleKeys.sort.tr(),
    builder: () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SortTile(
          label: LocaleKeys.newest.tr(),
          value: SortBy.newest,
          groupValue: sortBy,
          onChanged: (SortBy? value) => setState(() => sortBy = value),
        ),
        SortTile(
          label: LocaleKeys.oldest.tr(),
          value: SortBy.oldest,
          groupValue: sortBy,
          onChanged: (SortBy? value) => setState(() => sortBy = value),
        ),
        SortTile(
          label: LocaleKeys.the_highest_cost.tr(),
          value: SortBy.highest,
          groupValue: sortBy,
          onChanged: (SortBy? value) => setState(() => sortBy = value),
        ),
        SortTile(
          label: LocaleKeys.the_lowest_cost.tr(),
          value: SortBy.lowest,
          groupValue: sortBy,
          onChanged: (SortBy? value) => setState(() => sortBy = value),
        ),
        const SizedBox(height: 8),
      ],
    ),
  );
}
