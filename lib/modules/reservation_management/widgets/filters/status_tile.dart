import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class StatusTile extends StatelessWidget {
  final String title;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  const StatusTile({
    required this.title,
    required this.isSelected,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      border: Border.all(
        color: isSelected
            ? context.appColors.primary
            : context.appColors.outlineVariant,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!isSelected),
      child: ListTile(
        horizontalTitleGap: 0,
        shape: InputBorder.none,
        title: Text(title),
        leading: Checkbox(
          value: isSelected,
          onChanged: (bool? value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    ),
  );
}
