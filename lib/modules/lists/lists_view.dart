import 'package:auto_route/auto_route.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/subscription_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/helpers.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ListsView extends StatelessWidget {
  final AppServices appServices = GetIt.I.get<AppServices>();
  late final User user;
  late final Salon salon;
  late final bool isUserSpecialist;
  late final bool isUserAdmin;
  late final bool isSwitchUserEnable;
  late final bool isDemoMode;

  ListsView({super.key}) {
    user = appServices.user ?? kNullUser;
    salon = appServices.salon ?? kNullSalon;
    isUserSpecialist = user.role.isSpecialist;
    isUserAdmin = user.role.isAdmin;
    isSwitchUserEnable = appServices.authSettings?.isSwitchUserEnable ?? false;
    isDemoMode = salon.status.isDemo;
  }

  bool isFunctionAccessible(BuildContext context) =>
      appServices.isFunctionAccessible(
        context: context,
        showSheet: true,
        action: FunctionAction.other,
      );

  Widget getRowItem({
    required Function() onTap,
    required String title,
    required TextStyle textStyle,
    required IconData icon,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4)),
            ),
            width: double.infinity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: kWhiteColor100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: kDarkWhiteColor500),
                ),
                Text(title, textAlign: TextAlign.right, style: textStyle),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: kDarkWhiteColor400,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final TextStyle titleStyle = textTheme.titleMedium!.copyWith(
      fontWeight: FontWeight.w400,
    );
    final StackRouter appRouter = context.appRouter;

    bool isLoading = false;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.the_list.tr())),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<ListsCubit>(
              create: (BuildContext context) {
                final ListsCubit cubit = ListsCubit(
                  user: user,
                  salon: salon,
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                );

                // Check setup status
                if (appServices.isAbleToCompleteSetupProcess) {
                  appRouter.push(
                    SetupSalonRoute(
                      onSetupCompleted: (
                        bool isSpecialistDone,
                        bool isServicesDone,
                        bool isOpeningHoursDone,
                      ) {
                        cubit
                          ..updateSetupStatus(
                            isSpecialistsCompleted: isSpecialistDone,
                            isServicesCompleted: isServicesDone,
                            isWorkingHoursCompleted: isOpeningHoursDone,
                          )
                          ..updateSalon(appServices.salon!);
                      },
                    ),
                  );
                }

                return cubit;
              },
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState, String>(
            selector: (UserSettingsState state) =>
                state.userPreferences.dateFormat,
            builder: (BuildContext context, String dateFormat) =>
                BlocBuilder<ListsCubit, ListsState>(
              builder: (BuildContext context, ListsState state) {
                final User user = state.user;
                final Salon salon = state.salon;
                final SubscriptionRecord? subscriptionRecord =
                    salon.subscription;

                return ListView(
                  padding: const EdgeInsets.only(bottom: 60),
                  children: <Widget>[
                    // 1- Title
                    // Padding(
                    //   padding: const EdgeInsetsDirectional.only(
                    //     top: 60.0,
                    //     bottom: 16,
                    //     start: 16,
                    //   ),
                    //   child: Text(
                    //     LocaleKeys.the_list.tr(),
                    //     style: textTheme.headlineMedium?.copyWith(
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   ),
                    // ),

                    // 2- User image
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor: kWhiteColor200,
                          backgroundImage: isUserAdmin
                              ? salon.imagePath.isBlank
                                  ? kPersonPlaceholder.image
                                  : CachedNetworkImageProvider(
                                      salon.imagePath ?? '',
                                    )
                              : user.imgUrl.isBlank
                                  ? kPersonPlaceholder.image
                                  : CachedNetworkImageProvider(
                                      user.imgUrl ?? ''),
                        ),
                      ),
                    ),

                    // 3- User name
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          isUserAdmin ? salon.name : user.name,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    // 4- Phone number
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          ((user.dialCode ?? '966') +
                                  (user.phoneNumber ?? '000000000'))
                              .formatPhoneNumber,
                          textDirection: TextDirection.ltr,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                            color: kDarkWhiteColor400,
                          ),
                        ),
                      ),
                    ),

                    // 5- Subscription status
                    if (subscriptionRecord != null)
                      Container(
                        decoration: kContainerDecoration,
                        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                        child: ClipRRect(
                          borderRadius: kDefaultRadius,
                          child: Column(
                            children: <Widget>[
                              // Subscription status
                              SimpleTableRow(
                                title: LocaleKeys.subscription_status.tr(),
                                value: subscriptionRecord.isActive
                                    ? LocaleKeys.active.tr()
                                    : LocaleKeys.expired.tr(),
                              ),

                              // Subscription type
                              SimpleTableRow(
                                title: LocaleKeys.type.tr(),
                                value: subscriptionRecord.subscriptionType,
                                isDark: true,
                              ),

                              // Duration
                              SimpleTableRow(
                                title: LocaleKeys.duration.tr(),
                                value:
                                    '${subscriptionRecord.duration} ${LocaleKeys.days.tr()}',
                              ),

                              // Start date
                              SimpleTableRow(
                                title: LocaleKeys.start_date.tr(),
                                value: subscriptionRecord.startDate.formatDate(
                                  dateFormat: dateFormat,
                                ),
                                isDark: true,
                              ),

                              // End date
                              SimpleTableRow(
                                title: LocaleKeys.end_date.tr(),
                                value: subscriptionRecord.endDate.formatDate(
                                  dateFormat: dateFormat,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    if (flavor.isNotProduction)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: StatefulBuilder(
                          builder: (BuildContext context, setState) =>
                              IndicatorButton(
                            isLoading: isLoading,
                            text: LocaleKeys.create_new_subscription.tr(),
                            onLoadingText: LocaleKeys.confirming.tr(),
                            onPressed: () async {
                              // Send request to create new subscription record
                              final SubscriptionRepository
                                  subscriptionRepository =
                                  SubscriptionRepository(
                                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                                salonId: salon.id,
                                userId: user.id,
                              );

                              setState(() => isLoading = true);

                              await subscriptionRepository
                                  .createSubscription(
                                    SubscriptionRecord(
                                      id: '1',
                                      startDate: DateTime.now(),
                                      endDate: DateTime.now().add(
                                        const Duration(days: 7),
                                      ),
                                      isActive: true,
                                      subscriptionType: 'basic',
                                      duration: 7,
                                    ),
                                  )
                                  .then(
                                    (
                                      Either<ApiException, SubscriptionRecord>
                                          value,
                                    ) =>
                                        value.fold(
                                      (ApiException error) {
                                        CustomSnackBar.error(
                                          context,
                                          message: error.message,
                                        );
                                      },
                                      (SubscriptionRecord subscriptionRecord) {
                                        context
                                            .read<ListsCubit>()
                                            .refreshUserData();
                                        CustomSnackBar.successful(
                                          context,
                                          message: LocaleKeys
                                              .subscription_created_successfully
                                              .tr(),
                                        );
                                      },
                                    ),
                                  )
                                  .whenComplete(
                                    () => setState(() => isLoading = false),
                                  );
                            },
                          ),
                        ),
                      ),

                    // Demo mode card
                    isDemoMode
                        ? Container(
                            margin: const EdgeInsets.all(20),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: kWhiteColor100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: kWhiteColor200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      // Title
                                      Flexible(
                                        child: AutoSizeText(
                                          LocaleKeys.you_are_in_demo_mode.tr(),
                                          maxLines: 3,
                                          style:
                                              textTheme.headlineSmall?.copyWith(
                                            color: kBlackColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),

                                      // Description
                                      Flexible(
                                        child: AutoSizeText(
                                          LocaleKeys.demo_mode_warning_message
                                              .tr(),
                                          maxLines: 3,
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kDarkWhiteColor500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Completing data button
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () async => launchUrl(
                                    Uri.parse(AppStrings.whatsappContactUrl),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      children: <InlineSpan>[
                                        const WidgetSpan(
                                          child: Padding(
                                            padding: EdgeInsetsDirectional.only(
                                              end: 8,
                                            ),
                                            child: Icon(
                                              Icons.call_outlined,
                                              color: kPrimaryColor,
                                            ),
                                          ),
                                        ),
                                        TextSpan(
                                          text: LocaleKeys.contact_us.tr(),
                                          style: textTheme.titleLarge?.copyWith(
                                            color: kPrimaryColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        :
                        // - Completed setup if the user is owner and the setup isn't completed
                        !isUserSpecialist
                            ? BlocBuilder<ListsCubit, ListsState>(
                                buildWhen:
                                    (ListsState previous, ListsState current) =>
                                        previous.isSalonSetupDone !=
                                            current.isSalonSetupDone ||
                                        state.isSpecialistsCompleted !=
                                            current.isSpecialistsCompleted ||
                                        state.isServicesCompleted !=
                                            current.isServicesCompleted ||
                                        state.isWorkingHoursCompleted !=
                                            current.isWorkingHoursCompleted,
                                builder:
                                    (BuildContext context, ListsState state) {
                                  double progressPercentage =
                                      (state.isSpecialistsCompleted ? 1 : 0) +
                                          (state.isServicesCompleted ? 1 : 0) +
                                          (state.isWorkingHoursCompleted
                                              ? 1
                                              : 0);

                                  return state.isSalonSetupDone
                                      ? kEmptyWidget
                                      : Container(
                                          margin: const EdgeInsets.all(20),
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: kWhiteColor100,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: kWhiteColor200,
                                              width: 1,
                                            ),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: <Widget>[
                                                  Expanded(
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: <Widget>[
                                                        // Title
                                                        Flexible(
                                                          child: AutoSizeText(
                                                            LocaleKeys
                                                                .complete_your_data
                                                                .tr(),
                                                            maxLines: 3,
                                                            style: textTheme
                                                                .headlineSmall
                                                                ?.copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ),

                                                        // Description
                                                        Flexible(
                                                          child: AutoSizeText(
                                                            LocaleKeys
                                                                .complete_your_data_to_improve_your_experience
                                                                .tr(),
                                                            maxLines: 3,
                                                            style: textTheme
                                                                .bodyLarge
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // Completing data button
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () => appRouter.push(
                                                      SetupSalonRoute(
                                                        onSetupCompleted: (
                                                          bool isSpecialistDone,
                                                          bool isServicesDone,
                                                          bool
                                                              isOpeningHoursDone,
                                                        ) {
                                                          context
                                                              .read<
                                                                  ListsCubit>()
                                                              .updateSetupStatus(
                                                                isSpecialistsCompleted:
                                                                    isSpecialistDone,
                                                                isServicesCompleted:
                                                                    isServicesDone,
                                                                isWorkingHoursCompleted:
                                                                    isOpeningHoursDone,
                                                              );
                                                          context
                                                              .read<
                                                                  ListsCubit>()
                                                              .updateSalon(
                                                                appServices
                                                                    .salon!,
                                                              );
                                                        },
                                                      ),
                                                    ),
                                                    child: RichText(
                                                      text: TextSpan(
                                                        children: <InlineSpan>[
                                                          const WidgetSpan(
                                                            child: Padding(
                                                              padding:
                                                                  EdgeInsetsDirectional
                                                                      .only(
                                                                end: 8,
                                                              ),
                                                              child: Icon(
                                                                Icons
                                                                    .edit_outlined,
                                                                color:
                                                                    kPrimaryColor,
                                                              ),
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text: LocaleKeys
                                                                .completing
                                                                .tr(),
                                                            style: textTheme
                                                                .titleLarge
                                                                ?.copyWith(
                                                              color:
                                                                  kPrimaryColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              kVerticalSpace,

                                              // Progress bar
                                              Row(
                                                children: <Widget>[
                                                  // Percentage text
                                                  Text(
                                                    '${(progressPercentage / 3 * 100).toStringAsFixed(0)}%',
                                                    style: textTheme.titleLarge
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  kHorizontalSpace,

                                                  Expanded(
                                                    child:
                                                        LinearProgressIndicator(
                                                      backgroundColor:
                                                          kWhiteColor,
                                                      valueColor:
                                                          const AlwaysStoppedAnimation<
                                                                  Color>(
                                                              kPrimaryColor),
                                                      minHeight: 10,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        100,
                                                      ),
                                                      value:
                                                          progressPercentage /
                                                              3,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                },

                                // Center(
                                //         child: Padding(
                                //           padding: const EdgeInsetsDirectional.only(
                                //             top: 16.0,
                                //             bottom: 8,
                                //           ),
                                //           child: GestureDetector(
                                //             behavior: HitTestBehavior.opaque,
                                //             onTap: () => appRouter.push(
                                //               SetupSalonRoute(
                                //                 onSetupCompleted: () {
                                //                   context
                                //                       .read<ListsCubit>()
                                //                       .updateSalon(appServices.salon!);
                                //                 },
                                //               ),
                                //             ),
                                //             child: RichText(
                                //               text: TextSpan(
                                //                 children: <InlineSpan>[
                                //                   const WidgetSpan(
                                //                     child: Padding(
                                //                       padding: EdgeInsetsDirectional.only(
                                //                         end: 8,
                                //                       ),
                                //                       child: Icon(
                                //                         Icons.edit_outlined,
                                //                         color: kPrimaryColor,
                                //                       ),
                                //                     ),
                                //                   ),
                                //                   TextSpan(
                                //                     text: LocaleKeys.setup_your_account
                                //                         .tr(),
                                //                     style: textTheme.titleLarge?.copyWith(
                                //                       color: kPrimaryColor,
                                //                       fontWeight: FontWeight.w500,
                                //                     ),
                                //                   ),
                                //                 ],
                                //               ),
                                //             ),
                                //           ),
                                //         ),
                                //       ),
                              )
                            : kEmptyWidget,

                    // 5- My account title
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 30.0,
                        bottom: 12,
                        start: 16,
                      ),
                      child: Text(
                        LocaleKeys.my_account.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                        ),
                      ),
                    ),

                    // 6- My account list
                    //   6.1- Account information
                    //   6.2- Purchase
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          // 6.1- Account information
                          getRowItem(
                            onTap: () async => appRouter.push(
                              AccountInformationRoute(
                                onUpdated:
                                    (User? updatedUser, Salon? updatedSalon) {
                                  if (updatedUser != null) {
                                    context.read<ListsCubit>().updateUser(
                                          updatedUser,
                                        );
                                  }
                                  if (updatedSalon != null) {
                                    context.read<ListsCubit>().updateSalon(
                                          updatedSalon,
                                        );
                                  }
                                },
                              ),
                            ),
                            title: LocaleKeys.account_data.tr(),
                            textStyle: titleStyle,
                            icon: Icons.person_2_outlined,
                          ),

                          // 6.2- Purchase
                          getRowItem(
                            onTap: () => appRouter.push(
                              const PurchasesManagementRoute(),
                            ),
                            title: LocaleKeys.purchases.tr(),
                            textStyle: titleStyle,
                            icon: Icons.shopping_cart_outlined,
                          ),

                          // 6.3- Financial record
                          if (!user.role.isAdmin)
                            getRowItem(
                              onTap: () => appRouter.push(
                                FinancialHistoryRoute(
                                  specialistId: user.id ?? '',
                                ),
                              ),
                              title: LocaleKeys.financial_record.tr(),
                              textStyle: titleStyle,
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                        ],
                      ),
                    ),

                    // 7- Settings title
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 30.0,
                        bottom: 12,
                        start: 16,
                      ),
                      child: Text(
                        LocaleKeys.settings.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                        ),
                      ),
                    ),

                    // 8- Settings list
                    //   8.1- App settings
                    //   8.2- Salon settings
                    //   8.2- Specialists management
                    //   8.3- Services management
                    //   8.5- Opening hours
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          // 8.1- App settings
                          getRowItem(
                            onTap: () =>
                                appRouter.push(const AppSettingsRoute()),
                            title: LocaleKeys.settings.tr(),
                            textStyle: titleStyle,
                            icon: Icons.settings_outlined,
                          ),

                          // 8.2- Salon settings
                          getRowItem(
                            onTap: () =>
                                appRouter.push(const SalonSettingsRoute()),
                            title: LocaleKeys.salon_settings.tr(),
                            textStyle: titleStyle,
                            icon: Icons.storefront_outlined,
                          ),

                          // 8.2- Specialists management (only for owner)
                          if (user.role.isAdmin)
                            getRowItem(
                              onTap: () => appRouter.push(
                                SpecialistsManagementRoute(
                                  onSpecialistAdded: () {
                                    if (!state.isSalonSetupDone) {
                                      context
                                          .read<ListsCubit>()
                                          .updateSetupStatus(
                                            isSpecialistsCompleted: true,
                                          );
                                    }
                                  },
                                ),
                              ),
                              title: LocaleKeys.specialists.tr(),
                              textStyle: titleStyle,
                              icon: Icons.person_add_alt_1_outlined,
                            ),

                          // 8.3- Services management
                          getRowItem(
                            onTap: () => appRouter.push(
                              ServicesManagementRoute(
                                onServicesChanged: () {
                                  if (!state.isSalonSetupDone) {
                                    context
                                        .read<ListsCubit>()
                                        .updateSetupStatus(
                                          isServicesCompleted: true,
                                        );
                                  }
                                },
                              ),
                            ),
                            title: LocaleKeys.services_and_packages.tr(),
                            textStyle: titleStyle,
                            icon: Icons.playlist_add,
                          ),

                          // 8.5- Opening hours
                          getRowItem(
                            onTap: () => appRouter.push(
                              OpeningHoursRoute(
                                onWeekDaysChanged: (List<WeekDay> weekDays) {
                                  if (!state.isSalonSetupDone) {
                                    context
                                        .read<ListsCubit>()
                                        .updateSetupStatus(
                                          isWorkingHoursCompleted: true,
                                        );
                                  }
                                },
                              ),
                            ),
                            title: LocaleKeys.opening_hours.tr(),
                            textStyle: titleStyle,
                            icon: Icons.access_time_outlined,
                          ),
                        ],
                      ),
                    ),

                    // 9- Other title
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 30.0,
                        bottom: 12,
                        start: 16,
                      ),
                      child: Text(
                        LocaleKeys.other_k.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                        ),
                      ),
                    ),

                    // 10- Other list
                    //   10.1- Share app
                    //   10.2- Contact us
                    //   10.3- Terms and conditions
                    //   10.4- Switch account
                    //   10.5- Logout
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          // 10.1 - Share app
                          getRowItem(
                            onTap: () async {
                              SharePlus.instance.share(
                                ShareParams(
                                  title: LocaleKeys.share_app.tr(),
                                  uri: Uri.parse(AppStrings.invitationUrl),
                                ),
                              );
                            },
                            title: LocaleKeys.share_app.tr(),
                            textStyle: titleStyle,
                            icon: Icons.share_outlined,
                          ),
                          // 10.2- Contact us
                          getRowItem(
                            onTap: () async => launchUrl(
                              Uri.parse(AppStrings.whatsappContactUrl),
                              mode: LaunchMode.externalApplication,
                            ),
                            title: LocaleKeys.contact_us.tr(),
                            textStyle: titleStyle,
                            icon: Icons.call_outlined,
                          ),
                          // 10.3- Terms and conditions
                          getRowItem(
                            onTap: () async => context.pushRoute(
                              const TermsAndConditionsRoute(),
                            ),
                            title: LocaleKeys.terms_and_conditions.tr(),
                            textStyle: titleStyle,
                            icon: Icons.gavel,
                          ),
                          // 10.4- Switch account
                          getRowItem(
                            onTap: () => isFunctionAccessible(context)
                                ? appRouter.push(const SwitchAccountRoute())
                                : null,
                            title: LocaleKeys.switch_account.tr(),
                            textStyle: titleStyle,
                            icon: Icons.swap_horiz_outlined,
                          ),
                          // 10.5- Logout
                          getRowItem(
                            onTap: () async {
                              final TextTheme textTheme =
                                  Theme.of(context).textTheme;
                              CustomBottomSheet.show(
                                context.router.root.navigatorKey.currentContext?? context,
                                title: LocaleKeys.logout_confirmation_title.tr(),
                                height: 220,
                                widget: (BuildContext sheetContext) => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.logout_confirmation_message
                                          .tr(),
                                      style: textTheme.titleLarge,
                                      softWrap: true,
                                      maxLines: 4,
                                    ),
                                    SafeArea(
                                      top: false,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: <Widget>[
                                          Expanded(
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: kRedColor,
                                                foregroundColor: kWhiteColor,
                                              ),
                                              onPressed: () async {
                                                context.router.root.maybePop();
                                                if (GetIt.I.isRegistered<
                                                    ReservationManagementCubit>()) {
                                                  await GetIt.I.unregister<
                                                      ReservationManagementCubit>();
                                                }
                                                if (GetIt.I.isRegistered<
                                                    OnInitialized>()) {
                                                  await GetIt.I.unregister<
                                                      OnInitialized>();
                                                }
                                                await appServices
                                                    .signOut(
                                                      isLogoutPermanently:
                                                          !isSwitchUserEnable,
                                                    )
                                                    .then(
                                                      (value) async =>
                                                          isSwitchUserEnable
                                                              ? await appRouter
                                                                  .replaceNamed(
                                                                  '/${DeepLinks.switchAccount}',
                                                                )
                                                              : await appRouter
                                                                  .replace(
                                                                  const LoginRoute(),
                                                                ),
                                                    );
                                              },
                                              child:
                                                  Text(LocaleKeys.sign_out.tr()),
                                            ),
                                          ),
                                          kHorizontalSpace,
                                          Expanded(
                                            child: ElevatedButton(
                                              style:
                                                  kElevatedOutlinedButtonTheme,
                                              onPressed: () => context.router.root.maybePop(),
                                              child:
                                                  Text(LocaleKeys.cancel.tr()),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            title: LocaleKeys.sign_out.tr(),
                            textStyle: titleStyle.copyWith(color: kRedColor),
                            icon: Icons.logout_outlined,
                          ),
                        ],
                      ),
                    ),

                    if (flavor.isNotProduction)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('User Data: ', style: textTheme.titleLarge),
                              kVerticalSpace,
                              SelectableText(
                                user
                                    .toJson()
                                    .entries
                                    .map(
                                      (MapEntry<String, dynamic> e) =>
                                          '${e.key}: ${e.value}',
                                    )
                                    .join('\n'),
                                textDirection: TextDirection.ltr,
                                style: textTheme.titleMedium,
                              ),
                              kVerticalSpace,
                              kVerticalSpace,
                              Text('Salon Data: ', style: textTheme.titleLarge),
                              kVerticalSpace,
                              SelectableText(
                                salon
                                    .toJson()
                                    .entries
                                    .map(
                                      (MapEntry<String, dynamic> e) =>
                                          '${e.key}: ${e.value}',
                                    )
                                    .join('\n'),
                                textDirection: TextDirection.ltr,
                                style: textTheme.titleMedium,
                              ),
                            ],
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
