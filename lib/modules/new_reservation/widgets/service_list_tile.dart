import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
// ...existing code...
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class ServiceListTile extends StatelessWidget {
  final Function()? onTap;
  final AbstractService service;
  final bool? isSelected;
  final String currency;
  final ShapeBorder shape;
  final Widget? trailing;
  final bool removeBorder;
  final ImageProvider? imageOverride;

  const ServiceListTile({
    required this.service,
    required this.currency,
    this.onTap,
    this.isSelected,
    this.shape = const RoundedRectangleBorder(
      side: BorderSide.none,
      borderRadius: BorderRadius.zero,
    ),
    this.trailing,
    this.removeBorder = false,
    this.imageOverride,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return CustomListTile(
      leadingHeight: 80,
      image:
          imageOverride ??
          (service.imgUrl.isNotBlank
              ? CachedNetworkImageProvider(service.imgUrl!)
              : kServicePlaceholder.image),
      selectable: false,
      margin: EdgeInsets.zero,
      elevation: 0,
      onPress: onTap,
      backgroundColor: Colors.transparent,
      borderColor: removeBorder
          ? Colors.transparent
          : (isSelected == true
                ? context.appColors.primary
                : context.appColors.outline),
      trailingMargin: 0,
      title: Flexible(
        child: Align(
          alignment: Alignment.topLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              service is ServicesPackage
                  ? Icon(
                      Icons.redeem_rounded,
                      color: context.appColors.primary,
                      size: 24,
                    )
                  : Icon(
                      Icons.content_cut_rounded,
                      color: context.appColors.info,
                      size: 24,
                    ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  service.name,
                  textAlign: TextAlign.start,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      ),
      subTitle1: MoneyText(
        currency: currency,
        value: service.price,
        valueStyle: textTheme.titleMedium?.copyWith(
          color: context.appColors.onSurfaceSecondary,
          fontWeight: FontWeight.w400,
        ),
      ),
      trailing:
          trailing ??
          (isSelected == null
              ? null
              : Checkbox(
                  value: isSelected,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (bool? value) => onTap?.call(),
                )),
    );
  }
}
