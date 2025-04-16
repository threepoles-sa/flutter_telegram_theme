import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class ServiceListTile extends StatelessWidget {
  final Function()? onTap;
  final AbstractService service;
  final bool isSelected;

  const ServiceListTile({
    required this.service,
    this.onTap,
    this.isSelected = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ListTile(
        shape: const RoundedRectangleBorder(
          side: BorderSide.none,
          borderRadius: BorderRadius.zero,
        ),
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
            Text(
              service.name,
              style: textTheme.bodyLarge,
            ),
          ],
        ),
        subtitle: Text(
          service.description ?? '',
          style: textTheme.bodySmall?.copyWith(
            color: kDarkWhiteColor500,
          ),
        ),
        trailing: Text(
          '${service.price.toCurrency} ${LocaleKeys.sar.tr()}',
          style: textTheme.bodyLarge,
        ),
      ),
    );
  }
}
