import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/widgets/specialist_working_hours_card.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/cubit/specialist_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/ui_remote_elements.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:sharik_app_core/widgets/contract_record.dart';
import 'package:sharik_app_core/widgets/incentive_card.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/num_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

part 'widgets/current_contract_summary.dart';
part 'widgets/role_tab_selector.dart';

@RoutePage()
class SpecialistDetailsView extends StatefulWidget {
  final User specialist;
  final List<Contract>? userContracts;
  final List<Incentive>? userIncentives;
  final Function(User)? onSpecialistUpdated;
  final Function(Contract)? onContractAdded;
  final Function(Incentive)? onIncentiveAdded;

  const SpecialistDetailsView({
    required this.specialist,
    this.userContracts,
    this.userIncentives,
    this.onSpecialistUpdated,
    this.onContractAdded,
    this.onIncentiveAdded,
    super.key,
  });

  @override
  State<SpecialistDetailsView> createState() => _SpecialistDetailsViewState();
}

class _SpecialistDetailsViewState extends State<SpecialistDetailsView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final bool isDeactivateContractsEnabled = FirebaseRemoteConfig.instance
      .getBool(RemoteConfigKeys.isDeactivateContractEnabled);
  late Salon salon;
  late User currentUser;
  bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
    action: FunctionAction.other,
    showSheet: true,
    context: context,
  );

  @override
  void initState() {
    super.initState();
    salon = appServices.salon ?? kNullSalon;
    currentUser = appServices.user ?? kNullUser;
  }

  void _showDeleteIncentiveConfirmation({
    required BuildContext context,
    required Incentive incentive,
    required TextTheme textTheme,
    required ButtonStyle? elevatedButtonStyle,
  }) {
    if (!isFunctionActionAccessible()) {
      return;
    }

    bool isLoading = false;
    CustomBottomSheet.show(
      context,
      height: 350,
      enableDrag: false,
      isDismissible: false,
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext sheetContext, setState) => Column(
          children: <Widget>[
            const Spacer(),
            // Remove asset image
            Image.asset(AppStrings.emptyBoxImage, height: 130, width: 130),
            kVerticalSpace,

            // Title
            Text(
              LocaleKeys.are_you_sure_to_delete.tr(),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),

            const Spacer(),

            // Buttons
            Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Confirm button
                  Expanded(
                    child: IndicatorButton(
                      isLoading: isLoading,
                      text: LocaleKeys.yes_delete.tr(),
                      onLoadingText: LocaleKeys.deleting.tr(),
                      bgColor: kRedColor,
                      onPressed: () {
                        if (isLoading) {
                          return;
                        }

                        setState(() => isLoading = true);
                        context
                            .read<SpecialistDetailsCubit>()
                            .cancelIncentive(incentive)
                            .then((Either<String, Incentive> value) {
                              setState(() => isLoading = false);
                              return value.fold(
                                (String l) {
                                  CustomSnackBar.error(context, message: l);
                                },
                                (Incentive r) {
                                  CustomSnackBar.successful(
                                    context,
                                    message: LocaleKeys.successfully_confirmed
                                        .tr(),
                                  );
                                  Navigator.of(sheetContext).pop();
                                },
                              );
                            });
                      },
                    ),
                  ),
                  kHorizontalSpace,

                  // Undo button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          isLoading ? null : Navigator.of(sheetContext).pop(),
                      style: elevatedButtonStyle?.copyWith(
                        shape: WidgetStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(kRadius),
                            side: const BorderSide(color: kWhiteColor300),
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.all(kTransparent),
                      ),
                      child: Text(
                        LocaleKeys.undo.tr(),
                        style: elevatedButtonStyle?.textStyle
                            ?.resolve(WidgetState.values.toSet())
                            ?.copyWith(color: kDarkWhiteColor500),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            kVerticalSpace,
          ],
        ),
      ),
    );
  }

  void _showDeleteContractConfirmation({
    required BuildContext context,
    required TextTheme textTheme,
    required ButtonStyle? elevatedButtonStyle,
  }) {
    if (!isFunctionActionAccessible()) {
      return;
    }

    bool isLoading = false;
    CustomBottomSheet.show(
      context,
      height: 400,
      enableDrag: false,
      isDismissible: false,
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext sheetContext, setState) => Column(
          children: <Widget>[
            const Spacer(),
            // Remove asset image
            const Icon(Icons.warning_amber_rounded, color: kYellow, size: 80),
            kVerticalSpace,

            // Title
            Text(
              LocaleKeys.cancel_contract_confirmation.tr(),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),

            const Spacer(),
            // Buttons
            Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Confirm button
                  Expanded(
                    child: IndicatorButton(
                      isLoading: isLoading,
                      text: LocaleKeys.yes_cancel.tr(),
                      onLoadingText: LocaleKeys.deleting.tr(),
                      bgColor: kRedColor,
                      onPressed: () {
                        if (isLoading) {
                          return;
                        }
                        setState(() => isLoading = true);
                        context
                            .read<SpecialistDetailsCubit>()
                            .deleteCurrentContract()
                            .then((String? error) {
                              setState(() => isLoading = false);

                              if (error != null) {
                                CustomSnackBar.error(context, message: error);
                              } else {
                                context.showSuccessSnackBar(
                                  message: LocaleKeys
                                      .contract_cancelled_successfully
                                      .tr(),
                                );
                                Navigator.of(sheetContext).pop();
                              }
                            });
                      },
                    ),
                  ),
                  kHorizontalSpace,
                  // Undo button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          isLoading ? null : Navigator.of(sheetContext).pop(),
                      style: elevatedButtonStyle?.copyWith(
                        shape: WidgetStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(kRadius),
                            side: const BorderSide(color: kWhiteColor300),
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.all(kTransparent),
                      ),
                      child: Text(
                        LocaleKeys.undo.tr(),
                        style: elevatedButtonStyle?.textStyle
                            ?.resolve(WidgetState.values.toSet())
                            ?.copyWith(color: kDarkWhiteColor500),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            kVerticalSpace,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.appRouter;
    final TextStyle? infoTitleStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );
    final TextStyle? emptyListTextStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );
    final TextStyle? emptyListDescriptionTextStyle = textTheme.titleMedium
        ?.copyWith(color: kGrayColor500, fontWeight: FontWeight.w400);
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;
    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.team_member_details.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<SpecialistDetailsCubit>(
              create: (BuildContext context) => SpecialistDetailsCubit(
                UserRepository(
                  userId: appServices.user?.id ?? '',
                  salonId: salon.id ?? '',
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                ),
                specialist: widget.specialist,
              ),
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
            BlocProvider<AvailableRolesCubit>.value(
              value: GetIt.I<AvailableRolesCubit>(),
            ),
            BlocProvider<OpeningHoursCubit>(
              create: (BuildContext context) {
                final List<WeekDay> initWeekDays = salon.weekDays.toList()
                  ..sort((WeekDay a, WeekDay b) => a.index - b.index);

                final UserRepository userRepository = UserRepository(
                  userId: currentUser.id ?? '',
                  salonId: salon.id ?? '',
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                );
                final SalonRepository salonRepository = SalonRepository(
                  userId: currentUser.id ?? '',
                  salonId: salon.id ?? '',
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                );

                return OpeningHoursCubit(
                  salonRepository,
                  userRepository,
                  weekDays: initWeekDays,
                )..init();
              },
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple3<String, String, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple3<String, String, Currency?>(
                  state.userPreferences.timeFormat,
                  state.userPreferences.dateFormat,
                  state.salonSettings?.currency,
                ),
            builder: (BuildContext context, Tuple3<String, String, Currency?> settings) {
              final String timeFormat = settings.value1;
              final String dateFormat = settings.value2;

              final String currency = settings.value3?.code ?? '';

              return BlocBuilder<
                SpecialistDetailsCubit,
                SpecialistDetailsState
              >(
                buildWhen:
                    (
                      SpecialistDetailsState previous,
                      SpecialistDetailsState current,
                    ) =>
                        previous.moduleStatus != current.moduleStatus ||
                        previous.requestStatus != current.requestStatus ||
                        previous.specialist != current.specialist,
                builder: (BuildContext context, SpecialistDetailsState state) {
                  final bool isActive = state.specialist.isActivated;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 180),
                    child: Column(
                      children: <Widget>[
                        // Role selection TabBar
                        if (isActive &&
                            PermissionHelper.hasPermission(
                              PermissionKey.manageTeamRoles,
                            ))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child:
                                BlocBuilder<
                                  SpecialistDetailsCubit,
                                  SpecialistDetailsState
                                >(
                                  buildWhen:
                                      (
                                        SpecialistDetailsState previous,
                                        SpecialistDetailsState current,
                                      ) =>
                                          previous.specialist !=
                                          current.specialist,
                                  builder:
                                      (
                                        BuildContext context,
                                        SpecialistDetailsState state,
                                      ) =>
                                          BlocBuilder<
                                            AvailableRolesCubit,
                                            AvailableRolesState
                                          >(
                                            builder:
                                                (
                                                  BuildContext context,
                                                  AvailableRolesState
                                                  rolesState,
                                                ) {
                                                  // Get available roles or default to specialist
                                                  final List<UserRole>
                                                  availableRoles =
                                                      rolesState.hasRoles
                                                      ? rolesState.roles
                                                      : <UserRole>[
                                                          const UserRole(
                                                            value: 'specialist',
                                                            name: 'specialist',
                                                          ),
                                                        ];

                                                  return RoleTabSelector(
                                                    availableRoles:
                                                        availableRoles,
                                                    currentRoles:
                                                        state.specialist.roles,
                                                    onSpecialistUpdated: widget
                                                        .onSpecialistUpdated,
                                                    isFunctionActionAccessible:
                                                        isFunctionActionAccessible,
                                                    textTheme: textTheme,
                                                    isLoading:
                                                        rolesState.isLoading,
                                                  );
                                                },
                                          ),
                                ),
                          ),

                        // Specialist info
                        BlocBuilder<
                          SpecialistDetailsCubit,
                          SpecialistDetailsState
                        >(
                          buildWhen:
                              (
                                SpecialistDetailsState previous,
                                SpecialistDetailsState current,
                              ) => previous.specialist != current.specialist,
                          builder: (BuildContext context, SpecialistDetailsState state) {
                            final User specialist = state.specialist;
                            return InfoCard(
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    LocaleKeys.team_member_data.tr(),
                                    style: infoTitleStyle,
                                  ),

                                  // Edit specialists button (permission-gated)
                                  PermissionHelper.hasPermission(
                                        PermissionKey.editTeamMember,
                                      )
                                      ? InkWell(
                                          onTap: () async {
                                            if (!isFunctionActionAccessible()) {
                                              return;
                                            }

                                            await appRouter.push(
                                              SpecialistEditingRoute(
                                                specialist: context
                                                    .read<
                                                      SpecialistDetailsCubit
                                                    >()
                                                    .state
                                                    .specialist,
                                                onSpecialistUpdated:
                                                    (User updatedUser) {
                                                      context
                                                          .read<
                                                            SpecialistDetailsCubit
                                                          >()
                                                          .updateSpecialist(
                                                            specialist:
                                                                updatedUser,
                                                          );
                                                      widget.onSpecialistUpdated
                                                          ?.call(updatedUser);
                                                    },
                                              ),
                                            );
                                          },
                                          child: Row(
                                            children: <Widget>[
                                              const Icon(
                                                Icons.edit_outlined,
                                                color: kDarkGreenColor,
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsetsDirectional.only(
                                                      start: 6,
                                                    ),
                                                child: Text(
                                                  LocaleKeys.edit.tr(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                        color: kDarkGreenColor,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : kEmptyWidget,
                                ],
                              ),
                              bodyPadding: EdgeInsets.zero,
                              body: CustomListTile(
                                selectable: false,
                                borderColor: kTransparent,
                                leadingHeight: widget.specialist.email.isBlank
                                    ? null
                                    : 150,
                                image: state.specialist.imgUrl.isBlank
                                    ? kPersonPlaceholder.image
                                    : CachedNetworkImageProvider(
                                        state.specialist.imgUrl ?? '',
                                      ),
                                title: Flexible(
                                  child: Text(
                                    state.specialist.name,
                                    style: textTheme.titleLarge,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                subTitle1: Row(
                                  children: <Widget>[
                                    Column(
                                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          ((specialist.dialCode ?? '') +
                                                  (specialist.phoneNumber ??
                                                      ''))
                                              .formatPhoneNumber,
                                          textDirection: TextDirection.ltr,
                                        ),
                                        if (!widget.specialist.email.isBlank)
                                          Text(
                                            state.specialist.email ?? '',
                                            textDirection: TextDirection.ltr,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                subTitle2: RichText(
                                  text: TextSpan(
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: Colors.black,
                                    ),
                                    children: <TextSpan>[
                                      TextSpan(
                                        text:
                                            '${LocaleKeys.nationality.tr()}: ',
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kBlackColor900,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            state.specialist.getNationality(
                                              context,
                                            ) ??
                                            state.specialist.nationality ??
                                            '',
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kDarkWhiteColor500,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),

                                      // Vertical line
                                      const TextSpan(
                                        text: ' | ',
                                        style: TextStyle(
                                          color: kWhiteColor300,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      // Service time
                                      TextSpan(
                                        text:
                                            '${LocaleKeys.service_time_per_client.tr()}: ',
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kBlackColor900,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${state.specialist.aveTime} ${LocaleKeys.minute_symbol.tr()}',
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kDarkWhiteColor500,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        kVerticalSpace,

                        // Working Hours
                        if (isActive)
                          SpecialistWorkingHoursCard(
                            specialistId: state.specialist.id ?? '',
                            specialistName: state.specialist.name,
                            isReadOnly: false,
                          ),
                        if (isActive) kVerticalSpace,

                        // Contract info
                        if (PermissionHelper.hasPermission(
                          PermissionKey.viewTeamContracts,
                        ))
                          BlocBuilder<
                            SpecialistDetailsCubit,
                            SpecialistDetailsState
                          >(
                            buildWhen:
                                (
                                  SpecialistDetailsState previous,
                                  SpecialistDetailsState current,
                                ) =>
                                    previous.queryContracts !=
                                        current.queryContracts ||
                                    previous.moduleStatus !=
                                        current.moduleStatus,
                            builder: (BuildContext context, SpecialistDetailsState state) {
                              final List<Contract> contracts =
                                  state.queryContracts?.data.toList() ??
                                  <Contract>[];
                              final Contract? latestContract =
                                  state.queryContracts?.data.getActive;

                              return InfoCard(
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.contract_details.tr(),
                                      style: infoTitleStyle,
                                    ),

                                    // Edit contract button
                                    if (latestContract != null &&
                                        latestContract.isActive &&
                                        PermissionHelper.hasPermission(
                                          PermissionKey.manageTeamContracts,
                                        ))
                                      Row(
                                        spacing: 8,
                                        children: <Widget>[
                                          // New delete button
                                          if (isDeactivateContractsEnabled)
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () =>
                                                  PremiumHelper.wrapMethodWithPremium(
                                                    () {
                                                      _showDeleteContractConfirmation(
                                                        context: context,
                                                        textTheme: textTheme,
                                                        elevatedButtonStyle:
                                                            elevatedButtonStyle,
                                                      );
                                                    },
                                                    context: context,
                                                  ),
                                              child: Row(
                                                children: <Widget>[
                                                  const Icon(
                                                    Icons.delete_outline,
                                                    color: kRedColor,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsetsDirectional.only(
                                                          start: 6,
                                                        ),
                                                    child: Text(
                                                      LocaleKeys.cancel.tr(),
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                            color: kRedColor,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                          // Existing edit button
                                          if (isActive &&
                                              PermissionHelper.hasPermission(
                                                PermissionKey
                                                    .manageTeamContracts,
                                              ))
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () => PremiumHelper.wrapMethodWithPremium(() async {
                                                if (!isFunctionActionAccessible()) {
                                                  return;
                                                }
                                                await appRouter.push<Contract?>(
                                                  NewContractRoute(
                                                    specialistId:
                                                        widget.specialist.id ??
                                                        '',

                                                    // Only active contract
                                                    latestContract:
                                                        latestContract,
                                                    onContractAdded: (Contract contract) {
                                                      context
                                                          .read<
                                                            SpecialistDetailsCubit
                                                          >()
                                                          .addContract(
                                                            contract,
                                                          );
                                                      context.showSuccessSnackBar(
                                                        message: LocaleKeys
                                                            .updated_successfully
                                                            .tr(),
                                                      );
                                                    },
                                                  ),
                                                );
                                              }, context: context),
                                              child: Row(
                                                children: <Widget>[
                                                  const Icon(
                                                    Icons.edit_outlined,
                                                    color: kDarkGreenColor,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsetsDirectional.only(
                                                          start: 6,
                                                        ),
                                                    child: Text(
                                                      LocaleKeys.edit.tr(),
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                            color:
                                                                kDarkGreenColor,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                  ],
                                ),
                                bodyPadding: EdgeInsets.zero,
                                body: Center(
                                  child:
                                      state.queryContracts == null &&
                                          state.moduleStatus.isLoading
                                      ? CurrentContractSummary(
                                          contract: DummyData.contracts.first,
                                          currency: currency,
                                          timeFormat: timeFormat,
                                          dateFormat: dateFormat,
                                          isShimmer: true,
                                        )
                                      : contracts.isEmpty ||
                                            latestContract == null
                                      ? Column(
                                          children: <Widget>[
                                            // Contract asset image
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 22.0,
                                                bottom: 16.0,
                                              ),
                                              child: Image.asset(
                                                AppStrings.contractImage,
                                                height: 100,
                                                width: 100,
                                              ),
                                            ),

                                            // No contract changes history
                                            Text(
                                              LocaleKeys.no_details_until_now
                                                  .tr(),
                                              style: emptyListTextStyle,
                                              textAlign: TextAlign.center,
                                            ),

                                            // No contract changes history description
                                            Text(
                                              LocaleKeys
                                                  .no_contracts_details_until_now
                                                  .tr(),
                                              style:
                                                  emptyListDescriptionTextStyle,
                                              textAlign: TextAlign.center,
                                            ),

                                            // Add contract button
                                            Padding(
                                              padding: const EdgeInsets.all(26),
                                              child:
                                                  isActive &&
                                                      PermissionHelper.hasPermission(
                                                        PermissionKey
                                                            .manageTeamContracts,
                                                      )
                                                  ? GestureDetector(
                                                      behavior: HitTestBehavior
                                                          .opaque,
                                                      onTap: () async {
                                                        if (!isFunctionActionAccessible()) {
                                                          return;
                                                        }
                                                        await appRouter.push<
                                                          Contract?
                                                        >(
                                                          NewContractRoute(
                                                            specialistId:
                                                                widget
                                                                    .specialist
                                                                    .id ??
                                                                '',

                                                            // Only active contracts
                                                            latestContract:
                                                                latestContract,

                                                            onContractAdded: (Contract contract) {
                                                              context
                                                                  .read<
                                                                    SpecialistDetailsCubit
                                                                  >()
                                                                  .addContract(
                                                                    contract,
                                                                  );
                                                              context.showSuccessSnackBar(
                                                                message: LocaleKeys
                                                                    .updated_successfully
                                                                    .tr(),
                                                              );
                                                            },
                                                          ),
                                                        );
                                                      },
                                                      child: DottedBorder(
                                                        options:
                                                            const RectDottedBorderOptions(
                                                              strokeWidth: 1,
                                                              color:
                                                                  kDarkGreenColor,
                                                              dashPattern:
                                                                  <double>[
                                                                    8,
                                                                    10,
                                                                  ],
                                                            ),
                                                        child: SizedBox(
                                                          width:
                                                              double.maxFinite,
                                                          height: 60,
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: <Widget>[
                                                              const Icon(
                                                                Icons.add,
                                                                color:
                                                                    kDarkGreenColor,
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsetsDirectional.only(
                                                                      start: 12,
                                                                    ),
                                                                child: Text(
                                                                  LocaleKeys
                                                                      .add_contract_details
                                                                      .tr(),
                                                                  style: textTheme
                                                                      .titleLarge
                                                                      ?.copyWith(
                                                                        color:
                                                                            kDarkGreenColor,
                                                                      ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  : kEmptyWidget,
                                            ),
                                          ],
                                        )
                                      : CurrentContractSummary(
                                          contract: latestContract,
                                          currency: currency,
                                          timeFormat: timeFormat,
                                          dateFormat: dateFormat,
                                        ),
                                ).withPremiumOverlay(),
                              );
                            },
                          ),
                        kVerticalSpace,

                        // Incentives & Deductions history
                        if (PermissionHelper.hasPermission(
                          PermissionKey.viewTeamIncentivesDeductions,
                        ))
                          InfoCard(
                            title: Text(
                              LocaleKeys.bonuses_or_deductions.tr(),
                              style: infoTitleStyle,
                            ),
                            // contentPadding: EdgeInsets.zero,
                            body: BlocBuilder<SpecialistDetailsCubit, SpecialistDetailsState>(
                              buildWhen:
                                  (
                                    SpecialistDetailsState previous,
                                    SpecialistDetailsState current,
                                  ) =>
                                      previous.queryIncentives !=
                                          current.queryIncentives ||
                                      previous.moduleStatus !=
                                          current.moduleStatus,
                              builder: (BuildContext context, SpecialistDetailsState state) {
                                final List<Incentive> incentives =
                                    state.queryIncentives?.data.toList() ??
                                    <Incentive>[];
                                return Column(
                                  children: <Widget>[
                                    if (state.queryIncentives == null &&
                                        state.moduleStatus.isLoading)
                                      ...List<Widget>.generate(
                                        5,
                                        (int index) => IncentiveCard(
                                          key: ValueKey<String>(
                                            index.toString(),
                                          ),
                                          incentive: DummyData.incentives.first,
                                          currency: currency,
                                          dateFormat: dateFormat,
                                          trailing: null,
                                          isShimmer: true,
                                        ),
                                      )
                                    else if (incentives.isEmpty) ...<Widget>[
                                      // Incentive asset image
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16.0,
                                        ),
                                        child: Image.asset(
                                          AppStrings.contractChangesImage,
                                          height: 100,
                                          width: 100,
                                        ),
                                      ),

                                      // No incentives & deductions history
                                      Text(
                                        LocaleKeys
                                            .no_incentives_or_deductions_until_now
                                            .tr(),
                                        style: emptyListTextStyle,
                                        textAlign: TextAlign.center,
                                      ),

                                      // No incentives & deductions history description
                                      Text(
                                        LocaleKeys
                                            .no_incentives_or_discounts_have_been_added_yet
                                            .tr(),
                                        style: emptyListDescriptionTextStyle,
                                        textAlign: TextAlign.center,
                                      ),
                                      kVerticalSpace,
                                    ] else
                                      ...incentives.map(
                                        (Incentive incentive) => IncentiveCard(
                                          key: ValueKey<String>(
                                            incentive.id ?? '',
                                          ),
                                          incentive: incentive,
                                          currency: currency,
                                          dateFormat: dateFormat,
                                          trailing:
                                              isActive &&
                                                  PermissionHelper.hasPermission(
                                                    PermissionKey
                                                        .manageTeamIncentivesDeductions,
                                                  ) &&
                                                  !incentive.isCancelled
                                              ? GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  onTap: () {
                                                    _showDeleteIncentiveConfirmation(
                                                      context: context,
                                                      incentive: incentive,
                                                      textTheme: textTheme,
                                                      elevatedButtonStyle:
                                                          elevatedButtonStyle,
                                                    );
                                                  },
                                                  child: const Icon(
                                                    Icons.delete_outline,
                                                    color: kRedColor,
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),

                                    // Add incentive or deduction button
                                    Padding(
                                      padding: const EdgeInsets.only(top: 14),
                                      child:
                                          isActive &&
                                              PermissionHelper.hasPermission(
                                                PermissionKey
                                                    .manageTeamIncentivesDeductions,
                                              )
                                          ? GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                if (!isFunctionActionAccessible()) {
                                                  return;
                                                }
                                                await appRouter.push(
                                                  NewIncentiveRoute(
                                                    specialistId:
                                                        state.specialist.id ??
                                                        '',
                                                    onIncentiveAdded:
                                                        (
                                                          Incentive? incentive,
                                                        ) => incentive != null
                                                        ? context
                                                              .read<
                                                                SpecialistDetailsCubit
                                                              >()
                                                              .addIncentive(
                                                                incentive,
                                                              )
                                                        : null,
                                                  ),
                                                );
                                              },
                                              child: DottedBorder(
                                                // borderType: BorderType.RRect,
                                                // radius: const Radius.circular(
                                                //   kRadius,
                                                // ),
                                                // dashPattern: const <double>[
                                                //   8,
                                                //   10,
                                                // ],
                                                // color: kPrimaryColor,
                                                options:
                                                    const RectDottedBorderOptions(
                                                      strokeWidth: 1,
                                                      color: kDarkGreenColor,
                                                      dashPattern: <double>[
                                                        8,
                                                        10,
                                                      ],
                                                    ),
                                                child: SizedBox(
                                                  width: double.maxFinite,
                                                  height: 60,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: <Widget>[
                                                      const Icon(
                                                        Icons.add,
                                                        color: kDarkGreenColor,
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsetsDirectional.only(
                                                              start: 12,
                                                            ),
                                                        child: Text(
                                                          LocaleKeys
                                                              .add_incentive_or_deduction
                                                              .tr(),
                                                          style: textTheme
                                                              .titleLarge
                                                              ?.copyWith(
                                                                color:
                                                                    kDarkGreenColor,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            )
                                          : kEmptyWidget,
                                    ),
                                  ],
                                );
                              },
                            ).withPremiumOverlay(),
                          ),
                        kVerticalSpace,

                        // Contract changes history
                        if (PermissionHelper.hasPermission(
                          PermissionKey.viewTeamContracts,
                        ))
                          InfoCard(
                            bodyPadding: EdgeInsets.zero,
                            title: Text(
                              LocaleKeys.contract_changes.tr(),
                              style: infoTitleStyle,
                            ),
                            body: BlocBuilder<SpecialistDetailsCubit, SpecialistDetailsState>(
                              buildWhen:
                                  (
                                    SpecialistDetailsState previous,
                                    SpecialistDetailsState current,
                                  ) =>
                                      previous.queryContracts !=
                                          current.queryContracts ||
                                      previous.moduleStatus !=
                                          current.moduleStatus,
                              builder: (BuildContext context, SpecialistDetailsState state) {
                                final QueryList<Contract> queryContracts =
                                    state.queryContracts ??
                                    const QueryList<Contract>();
                                final bool hasMoreData =
                                    queryContracts.isNotLastPage;
                                final List<Contract> contracts =
                                    queryContracts.data;
                                return state.queryContracts == null &&
                                        state.moduleStatus.isLoading
                                    ? Column(
                                        children: List<Widget>.generate(
                                          5,
                                          (int index) => ContractRecord(
                                            key: ValueKey<String>(
                                              index.toString(),
                                            ),
                                            contract: DummyData.contracts.first,
                                            previousContract: null,
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 12,
                                              horizontal: 16,
                                            ),
                                            contractTextPadding:
                                                contractTextPadding,
                                            currency: currency,
                                            dateFormat: dateFormat,
                                            isShimmer: true,
                                          ),
                                        ),
                                      )
                                    : contracts.isEmpty
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          // Contract asset image
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 22.0,
                                              bottom: 16.0,
                                            ),
                                            child: Image.asset(
                                              AppStrings.contractChangesImage,
                                              height: 100,
                                              width: 100,
                                            ),
                                          ),

                                          // No contract changes history
                                          Text(
                                            LocaleKeys.no_changes_until_now
                                                .tr(),
                                            style: emptyListTextStyle,
                                            textAlign: TextAlign.center,
                                          ),

                                          // No contract changes history description
                                          Text(
                                            LocaleKeys
                                                .no_changes_have_been_made_yet
                                                .tr(),
                                            style:
                                                emptyListDescriptionTextStyle,
                                            textAlign: TextAlign.center,
                                          ),
                                          kVerticalSpace,
                                        ],
                                      )
                                    : Column(
                                        children: <Widget>[
                                          kGap14,
                                          ...contracts.map((Contract contract) {
                                            final Contract? previousContract =
                                                contracts.getNext(contract);

                                            return ContractRecord(
                                              contract: contract,
                                              dateFormat: dateFormat,
                                              previousContract:
                                                  previousContract,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                    horizontal: 16,
                                                  ),
                                              contractTextPadding:
                                                  contractTextPadding,
                                              showPreviousContractWidget:
                                                  !hasMoreData,
                                              currency: currency,
                                            );
                                          }),

                                          // Show more button
                                          if (PermissionHelper.hasAnyPermission(
                                            <Object?>[
                                              PermissionKey.viewTeamContracts,
                                              PermissionKey
                                                  .viewTeamIncentivesDeductions,
                                            ],
                                          ))
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                if (!isFunctionActionAccessible()) {
                                                  return;
                                                }
                                                appRouter.push(
                                                  FinancialHistoryRoute(
                                                    specialistId:
                                                        widget.specialist.id ??
                                                        '',
                                                    initQueryContracts:
                                                        state.queryContracts,
                                                    initQueryIncentives:
                                                        state.queryIncentives,
                                                    onIncentiveUpdated:
                                                        (Incentive incentive) {
                                                          final SpecialistDetailsCubit
                                                          cubit = context
                                                              .read<
                                                                SpecialistDetailsCubit
                                                              >();

                                                          if (incentive
                                                                  .deletedAt !=
                                                              null) {
                                                            cubit
                                                                .removeIncentive(
                                                                  incentive,
                                                                );
                                                          } else {
                                                            cubit
                                                                .updateIncentive(
                                                                  incentive,
                                                                );
                                                          }
                                                        },
                                                  ),
                                                );
                                              },
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: <Widget>[
                                                  const Padding(
                                                    padding:
                                                        EdgeInsetsDirectional.only(
                                                          end: 6,
                                                        ),
                                                    child: Icon(
                                                      Icons.add,
                                                      color: kDarkGreenColor,
                                                    ),
                                                  ),
                                                  Text(
                                                    LocaleKeys.show_more.tr(),
                                                    style: textTheme.titleLarge
                                                        ?.copyWith(
                                                          color:
                                                              kDarkGreenColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          kVerticalSpace,
                                        ],
                                      );
                              },
                            ).withPremiumOverlay(),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
