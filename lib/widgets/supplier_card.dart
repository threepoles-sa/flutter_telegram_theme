import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
// build_context_x is not required here
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class SupplierCard extends StatelessWidget {
  final Supplier? supplier;
  final bool selected;
  final VoidCallback? onTap;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool isLoading;

  const SupplierCard({
    super.key,
    this.supplier,
    this.selected = false,
    this.onTap,
    this.titleStyle,
    this.subtitleStyle,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    // Use a dummy supplier when requesting loading skeletons so the
    // same ListTile structure is shown by Skeletonizer.
    final Supplier displaySupplier =
        supplier ?? const Supplier(name: 'Test Test', phoneNumber: '123456789', dialCode: '966');

    final String name = displaySupplier.name.trim();
    final String phone = displaySupplier.fullPhoneNumber.trim();

    final String title = name.isNotEmpty
        ? name
        : (phone.isNotEmpty ? phone.formatPhoneNumber : 'Suppliers');
    final String subtitle = name.isNotEmpty && phone.isNotEmpty ? phone : '';

    final String initials = name.isNotEmpty
        ? name
              .split(RegExp(r'\s+'))
              .where((String part) => part.isNotEmpty)
              .take(2)
              .map((String part) => part.characters.first)
              .join()
              .toUpperCase()
        : (phone.isNotEmpty ? phone.characters.first : '?');

    const TextStyle defaultTitleStyle = TextStyle(fontSize: 17);
    const TextStyle defaultSubtitleStyle = TextStyle(
      fontSize: 16,
      color: kDarkWhiteColor,
    );

    return Skeletonizer(
      enabled: isLoading,
      child: ListTile(
        selected: selected,
        leading: Skeleton.shade(
          child: CircleAvatar(
            child: Text(initials, style: const TextStyle(height: .5)),
          ),
        ),
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            title,
            textDirection: TextDirection.ltr,
            style: titleStyle ?? defaultTitleStyle,
          ),
        ),
        subtitle: subtitle.isNotEmpty
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  subtitle.formatPhoneNumber,
                  textDirection: TextDirection.ltr,
                  style: subtitleStyle ?? defaultSubtitleStyle,
                ),
              )
            : null,
        trailing: const Skeleton.ignore(
          child: Icon(Icons.chevron_right, color: kDarkWhiteColor500),
        ),
        shape: kUnSelectedCardShapeBorder,
        onTap: onTap,
      ),
    );
  }
}
