import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/CustomListTile.dart';

/// The [PurchaseCard] widget represents a purchase card of a purchased invoice.
class PurchaseCard extends StatelessWidget {
  final Purchase purchase;
  final Function()? onPress;

  const PurchaseCard({required this.purchase, super.key, this.onPress});

  @override
  Widget build(BuildContext context) {
    final TextTheme appTextTheme = Theme.of(context).textTheme;

    final String languageCode = context.languageCode;

    /*
    * Build card title
    * */
    String result = '';
    int servicesCounter = 0;

    if (purchase.products.isNotEmpty) {
      for (int index = 0; index < purchase.products.length; index++) {
        index == 0
            ? result = purchase.products[index]?.name(languageCode) ?? ''
            : servicesCounter++;
      }
    } else {
      result = LocaleKeys.invoice.tr();
    }

    return Stack(
      alignment: AlignmentDirectional.topStart,
      children: <Widget>[
        CustomListTile(
          selectable: false,
          leadingHeight: 85,
          onPress: onPress,
          padding: const EdgeInsets.symmetric(vertical: 6),
          titlePadding: const EdgeInsets.only(left: 14, top: 30, right: 14),
          title: Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Spacer(
                  flex: 1,
                ),
                Expanded(
                  flex: 5,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          result,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                          style: appTextTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (servicesCounter != 0)
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              ' (+$servicesCounter ${LocaleKeys.products.tr()})',
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: appTextTheme.bodyMedium?.copyWith(
                                color: kBlackColor.withOpacity(0.6),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(
                  flex: 1,
                ),
                if (purchase.supplier != null) ...<Widget>[
                  Expanded(
                    flex: 8,
                    child: Text(
                      '${purchase.supplier!.name}${purchase.supplier!.phoneNumber.isNotEmpty && purchase.supplier!.name.isNotEmpty ? ' | ' : ''}${purchase.supplier!.phoneNumber.isNotEmpty ? purchase.supplier!.phoneNumber.formatPhoneNumber : ''}',
                      style:
                          appTextTheme.titleSmall?.copyWith(color: kGrayColor),
                    ),
                  ),
                ],
              ],
            ),
          ),
          trailing: Text(
            '${purchase.totalPrice} ${LocaleKeys.sar.tr()}',
            style:
                appTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),

        // Purchase local id
        Container(
          decoration: const BoxDecoration(
            color: kPrimaryColor,
            borderRadius: BorderRadius.all(Radius.circular(50)),
          ),
          margin: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          width: 30,
          height: 30,
          padding: const EdgeInsets.all(6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              purchase.localInvoiceId.toString(),
              textAlign: TextAlign.center,
              style: appTextTheme.bodySmall?.copyWith(color: Colors.white),
            ),
          ),
        ),

        // Purchases status
        Align(
          alignment: AlignmentDirectional.topEnd,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 13),
            margin: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
            decoration: BoxDecoration(
              color: purchase.isCanceled ? kRedBrighter : kPrimaryColorBrighter,
              borderRadius: const BorderRadius.all(Radius.circular(40)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                purchase.isCanceled
                    ? LocaleKeys.cancelled.tr()
                    : LocaleKeys.confirmed.tr(),
                style: kTagTextStyle.copyWith(
                  color: purchase.isCanceled ? kRedColor : kPrimaryColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
