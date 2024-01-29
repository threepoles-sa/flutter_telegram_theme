import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/double_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/purchase_details/cubit/purchase_details_cubit.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/product_card.dart';

@RoutePage()
class PurchaseDetailsView extends StatelessWidget {
  final Purchase purchase;
  final bool isNewPurchase;
  final User createdBy;
  final List<User> users;

  const PurchaseDetailsView({
    required this.purchase,
    required this.users,
    required this.createdBy,
    this.isNewPurchase = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final User currentUser = GetIt.I.get<AppServices>().user!;
    const EdgeInsetsGeometry rowPadding =
        EdgeInsets.symmetric(vertical: 8, horizontal: 12);
    const EdgeInsetsGeometry cardPadding = EdgeInsets.symmetric(vertical: 12);
    final String languageCode = context.languageCode;

    Widget getRow({
      required String title,
      required String value,
      bool isDark = false,
    }) =>
        Container(
          padding: rowPadding,
          color: isDark ? kWhiteColor100 : kWhiteColor,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  color: kDarkWhiteColor500,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                value,
                style: textTheme.titleMedium?.copyWith(
                  color: kDarkWhiteColor500,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.invoice_summary.tr()),
        ),
        body: BlocProvider<PurchaseDetailsCubit>(
          create: (BuildContext context) => PurchaseDetailsCubit(),
          child: BlocBuilder<PurchaseDetailsCubit, PurchaseDetailsState>(
            builder: (BuildContext context, PurchaseDetailsState state) =>
                ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 160),
              children: <Widget>[
                // 1. User details
                InfoCard(
                  margin: cardPadding,
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        LocaleKeys.user_data.tr(),
                        style: textTheme.titleMedium,
                      ),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.edit_outlined,
                            color: kDarkWhiteColor400,
                          ),
                          Text(
                            LocaleKeys.edit.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: kDarkWhiteColor400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: rowPadding,
                        child: Text(
                          users.first.name,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      Padding(
                        padding: rowPadding,
                        child: Text(
                          users.first.phoneNumber?.formatPhoneNumber ?? '',
                          style: textTheme.bodyLarge,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Purchase details
                InfoCard(
                  contentPadding: EdgeInsets.zero,
                  margin: cardPadding,
                  title: Text(
                    LocaleKeys.invoice_details.tr(),
                    style: textTheme.titleMedium,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      getRow(
                        title: LocaleKeys.created_by.tr(),
                        value: createdBy.name,
                      ),
                      getRow(
                        title: LocaleKeys.invoice_number.tr(),
                        value: purchase.sourceInvoiceId ?? '',
                        isDark: true,
                      ),
                      getRow(
                        title: LocaleKeys.invoice_category.tr(),
                        value: purchase.getCategoryName(languageCode) ?? '',
                      ),
                      getRow(
                        title: LocaleKeys.created_at.tr(),
                        value: purchase.createdAt.formatDate(),
                        isDark: true,
                      ),
                      getRow(
                        title: LocaleKeys.bought_date.tr(),
                        value:
                            '${purchase.boughtAt.formatDate()} - ${purchase.boughtAt.formatTime()}',
                      ),
                    ],
                  ),
                ),

                // 2. Payments
                InfoCard(
                  contentPadding: EdgeInsets.zero,
                  margin: cardPadding,
                  title: Text(
                    LocaleKeys.payments.tr(),
                    style: textTheme.titleMedium,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      getRow(
                        title: LocaleKeys.payment_method.tr(),
                        value: purchase.paymentMethod.tr(),
                      ),
                      getRow(
                        title: LocaleKeys.credit.tr(),
                        value:
                            '${purchase.totalPriceCredit.toCurrency} ${LocaleKeys.sar.tr()}',
                        isDark: true,
                      ),
                      getRow(
                        title: LocaleKeys.cash.tr(),
                        value:
                            '${purchase.totalPriceCash.toCurrency} ${LocaleKeys.sar.tr()}',
                      ),
                      getRow(
                        title: LocaleKeys.actual_price.tr(),
                        value:
                            '${purchase.totalPrice.toCurrency} ${LocaleKeys.sar.tr()}',
                        isDark: true,
                      ),
                      getRow(
                        title: LocaleKeys.discount.tr(),
                        value:
                            '${purchase.discount.toCurrency} ${LocaleKeys.sar.tr()}',
                      ),
                      getRow(
                        title: LocaleKeys.total.tr(),
                        value:
                            '${purchase.totalPrice.toCurrency} ${LocaleKeys.sar.tr()}',
                        isDark: true,
                      ),
                    ],
                  ),
                ),

                // 3. Products
                InfoCard(
                  margin: cardPadding,
                  title: Text(
                    LocaleKeys.products.tr(),
                    style: textTheme.titleMedium,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (final Product product in purchase.products)
                        ProductCard(product: product)
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
