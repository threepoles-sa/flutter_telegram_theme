import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/services_package_x.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class ServiceListTile extends StatelessWidget {
  final Function()? onTap;
  final AbstractService service;
  final bool isSelected;
  final String currency;
  final ShapeBorder shape;

  const ServiceListTile({
    required this.service,
    required this.currency,
    this.onTap,
    this.isSelected = false,
    this.shape = const RoundedRectangleBorder(
      side: BorderSide.none,
      borderRadius: BorderRadius.zero,
    ),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ListTile(
        tileColor: kTransparent,
        shape: shape,
        contentPadding: EdgeInsets.zero,
        title: Row(
          children: <Widget>[
            Checkbox(
              value: isSelected,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (bool? value) => onTap?.call(),
            ),

            // image
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: service.imgUrl.isBlank
                      ? Container(
                          color: kWhiteColor200,
                          child: kServicePlaceholder,
                        )
                      : CachedNetworkImage(
                          imageUrl: service.imgUrl ?? '',
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),

            // Service name
            Flexible(
              child: Text(
                service.name,
                softWrap: true,
                style: textTheme.bodyLarge,
              ),
            ),
          ],
        ),
        subtitle: service.description == null
            ? null
            : Text(
                service.description ?? '',
                style: textTheme.bodySmall?.copyWith(
                  color: kDarkWhiteColor500,
                ),
              ),
        trailing: Padding(
          padding: const EdgeInsetsDirectional.only(
            end: 8.0,
          ),
          child: service is ServicesPackage
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    MoneyText(
                      currency: currency,
                      value: service.price,
                      valueStyle: textTheme.bodyLarge?.copyWith(
                        color: (service as ServicesPackage).hasNegativeDiscount
                            ? Colors.orange
                            : null,
                      ),
                    ),
                    if ((service as ServicesPackage).hasNegativeDiscount) ...<Widget>[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.warning_rounded,
                        color: Colors.orange,
                        size: 16,
                      ),
                    ],
                  ],
                )
              : MoneyText(
                  currency: currency,
                  value: service.price,
                  valueStyle: textTheme.bodyLarge,
                ),
        ),
      ),
    );
  }
}
