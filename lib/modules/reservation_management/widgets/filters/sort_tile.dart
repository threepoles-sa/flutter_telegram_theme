import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';

class SortTile extends StatelessWidget {
  final String label;
  final SortBy value;
  final SortBy? groupValue;
  final ValueChanged<SortBy?> onChanged;

  const SortTile({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(
          color: groupValue == value ? kPrimaryColor : kLighterGrayColor,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: RadioListTile<SortBy>(
        value: value,
        groupValue: groupValue,
        shape: InputBorder.none,
        onChanged: onChanged,
        title: Text(label, style: textTheme.bodyLarge),
      ),
    );
  }
}
