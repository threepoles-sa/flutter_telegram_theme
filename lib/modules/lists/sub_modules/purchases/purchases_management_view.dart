import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/cubit/purchases_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/purchase_card.dart';

@RoutePage()
class PurchasesManagementView extends StatelessWidget {
  const PurchasesManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    final AppServices appServices = GetIt.I<AppServices>();

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.purchases.tr(),
          ),
          automaticallyImplyLeading: true,
        ),
        body: Container(
          margin: kScaffoldPadding,
          child: BlocProvider<PurchasesManagementCubit>(
            create: (BuildContext context) => PurchasesManagementCubit(
              PurchasesRepository(
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                salonId: appServices.salon?.id ?? '0',
                userId: appServices.user?.id ?? '0',
                isUserSpecialist: true,
              ),
            ),
            child:
                BlocBuilder<PurchasesManagementCubit, PurchasesManagementState>(
              buildWhen: (
                PurchasesManagementState previous,
                PurchasesManagementState current,
              ) =>
                  previous.dailyPurchases != current.dailyPurchases,
              builder: (BuildContext context, PurchasesManagementState state) {
                final Map<String, List<Purchase>> dailyPurchases =
                    state.dailyPurchases;

                return state.purchases.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            // Image
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Image.asset(
                                'assets/images/calender.png',
                                width: 130,
                              ),
                            ),

                            // Title
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6.0),
                              child: Text(
                                LocaleKeys.purchases.tr(),
                                style: textTheme.headlineLarge
                                    ?.copyWith(fontWeight: FontWeight.w500),
                              ),
                            ),

                            // Subtitle
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4.0),
                              child: Text(
                                LocaleKeys.there_no_purchases_currently.tr(),
                                textAlign: TextAlign.center,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kGrayColor500,
                                ),
                              ),
                            ),

                            // Button to move to [NewPurchaseView]
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 20.0,
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  if (state.dailyPurchases.isEmpty) {
                                    context
                                        .read<PurchasesManagementCubit>()
                                        .updatePurchases();
                                  }
                                  // context.router
                                  //     .push(const NewPurchaseRoute());
                                },
                                child: Text(
                                  LocaleKeys.adding_purchase.tr(),
                                  style: textTheme.titleLarge?.copyWith(
                                    color: kWhiteColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: <Widget>[
                          // Filter
                          GestureDetector(
                            onTap: () {
                              context
                                  .read<PurchasesManagementCubit>()
                                  .updatePurchases();
                            },
                            child: Container(
                              margin:
                                  const EdgeInsets.symmetric(vertical: 10.0),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 4.0,
                              ),
                              decoration: BoxDecoration(
                                color: kWhiteColor,
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  // Filter text
                                  Text(
                                    LocaleKeys.filter.tr(),
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: kGrayColor500,
                                    ),
                                  ),

                                  // Filter icon
                                  const Icon(
                                    Icons.filter_list,
                                    color: kGrayColor500,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // List of purchases
                          Expanded(
                            child: CustomScrollView(
                              slivers: <Widget>[
                                for (String dayIndex in dailyPurchases.keys)
                                  SliverPadding(
                                    padding: const EdgeInsets.all(8.0),
                                    sliver: SliverStickyHeader.builder(
                                      builder: (
                                        BuildContext context,
                                        SliverStickyHeaderState state,
                                      ) {
                                        final Purchase firstPurchase =
                                            dailyPurchases[dayIndex]!.first;
                                        return Container(
                                          width: size.width,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14.0,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              // Date
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  // Day name
                                                  Text(
                                                    firstPurchase.boughtAt
                                                        .getDayName(
                                                      languageCode,
                                                    ),
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),

                                                  // Date
                                                  RichText(
                                                    text: TextSpan(
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                        color: kGrayColor500,
                                                      ),
                                                      children: <InlineSpan>[
                                                        // Hijri date
                                                        TextSpan(
                                                          text:
                                                              '${firstPurchase.boughtAt.getHijriDate(
                                                            languageCode,
                                                          )} ${LocaleKeys.hijri.tr()}',
                                                        ),

                                                        // Gregorian date
                                                        TextSpan(
                                                          text:
                                                              ' - ${firstPurchase.boughtAt.formatDate()} ${LocaleKeys.gregorian.tr()}',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              // Numbers of purchases in this day
                                              Text(
                                                '(${dailyPurchases[dayIndex]!.length})',
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      sliver: SliverList(
                                        delegate: SliverChildBuilderDelegate(
                                          (BuildContext context, int i) {
                                            final Purchase purchase =
                                                dailyPurchases[dayIndex]![i];
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 8.0,
                                              ),
                                              child: PurchaseCard(
                                                purchase: purchase,
                                                user: const User(
                                                  name: 'name',
                                                ),
                                                onTap: () {
                                                  context.router.push(
                                                    PurchaseDetailsRoute(
                                                      purchase: purchase,
                                                      createdBy: const User(
                                                        name: 'name',
                                                        phoneNumber:
                                                            '966123456789',
                                                      ),
                                                      users: const <User>[
                                                        User(
                                                          name: 'name',
                                                          phoneNumber:
                                                              '966123456789',
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                          childCount:
                                              dailyPurchases[dayIndex]!.length,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // New purchase button
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: ElevatedButton(
                              onPressed: () {
                                context.router.push(const NewPurchaseRoute());
                              },
                              child: Text(
                                LocaleKeys.adding_purchase.tr(),
                                style: textTheme.titleLarge?.copyWith(
                                  color: kWhiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
              },
            ),
          ),
        ),
      ),
    );
  }
}
