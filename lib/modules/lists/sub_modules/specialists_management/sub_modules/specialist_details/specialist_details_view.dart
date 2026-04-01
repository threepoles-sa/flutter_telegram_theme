import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/cubit/specialist_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/ui_remote_elements.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:salon_template/widgets/specialists/incentive_card.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/num_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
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
  late Salon salon;
  late User currentUser;

  // store the cubit so we can access it from anywhere in the state
  late SpecialistDetailsCubit _detailsCubit;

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

  Future<void> _onRefreshContracts() async {
    if (mounted) {
      await _detailsCubit.getContracts();
    }
  }

  Future<void> _onRefreshIncentives() async {
    if (mounted) {
      await _detailsCubit.getIncentives();
    }
  }

  void _showDeleteIncentiveConfirmation({
    required BuildContext context,
    required Incentive incentive,
    required TextTheme textTheme,
    required ButtonStyle? elevatedButtonStyle,
    required AppColors appColors,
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
                      bgColor: appColors.error,
                      onPressed: () {
                        if (isLoading) {
                          return;
                        }

                        setState(() => isLoading = true);
                        _detailsCubit.cancelIncentive(incentive).then((
                          Either<String, Incentive> value,
                        ) {
                          setState(() => isLoading = false);
                          return value.fold(
                            (String l) {
                              CustomSnackBar.error(context, message: l);
                            },
                            (Incentive r) {
                              CustomSnackBar.successful(
                                context,
                                message: LocaleKeys.successfully_confirmed.tr(),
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
                            side: BorderSide(color: appColors.inputBorder),
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.all(
                          Colors.transparent,
                        ),
                      ),
                      child: Text(
                        LocaleKeys.undo.tr(),
                        style: elevatedButtonStyle?.textStyle
                            ?.resolve(WidgetState.values.toSet())
                            ?.copyWith(color: appColors.onSurfaceHint),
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
    required AppColors appColors,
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
            Icon(
              Icons.warning_amber_rounded,
              color: appColors.warning,
              size: 80,
            ),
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
                      bgColor: appColors.error,
                      onPressed: () {
                        if (isLoading) {
                          return;
                        }
                        setState(() => isLoading = true);
                        _detailsCubit.deleteCurrentContract().then((
                          String? error,
                        ) {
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
                            side: BorderSide(color: appColors.inputBorder),
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.all(
                          Colors.transparent,
                        ),
                      ),
                      child: Text(
                        LocaleKeys.undo.tr(),
                        style: elevatedButtonStyle?.textStyle
                            ?.resolve(WidgetState.values.toSet())
                            ?.copyWith(color: appColors.onSurfaceHint),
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
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;
    final AppColors appColors = context.appColors;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.team_member_details.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<SpecialistDetailsCubit>(
              create: (BuildContext context) {
                _detailsCubit = SpecialistDetailsCubit(
                  UserRepository(
                    userId: appServices.user?.id ?? '',
                    salonId: salon.id ?? '',
                    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  ),
                  specialist: widget.specialist,
                );
                return _detailsCubit;
              },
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
                            return CustomListTile(
                              backgroundColor: appColors.onPrimary,
                              selectable: false,
                              // borderColor: kTransparent,
                              margin: EdgeInsets.zero,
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
                              subTitle1: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  spacing: 8,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      ((specialist.dialCode ?? '') +
                                              (specialist.phoneNumber ?? ''))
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
                              ),
                              subTitle2: Column(
                                spacing: 8,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  RichText(
                                    text: TextSpan(
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: appColors.onSurface,
                                      ),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text:
                                              '${LocaleKeys.nationality.tr()}: ',
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: appColors.onSurfaceSecondary,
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
                                            color: appColors.onSurfaceHint,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),

                                        // Vertical line
                                        if (state.specialist.roles.contains(
                                          UserRole.specialist,
                                        )) ...<TextSpan>[
                                          TextSpan(
                                            text: ' | ',
                                            style: TextStyle(
                                              color: appColors.outlineVariant,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          // Service time
                                          TextSpan(
                                            text:
                                                '${LocaleKeys.service_time_per_client.tr()}: ',
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: appColors
                                                      .onSurfaceSecondary,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                          TextSpan(
                                            text:
                                                '${state.specialist.aveTime} ${LocaleKeys.minute_symbol.tr()}',
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color:
                                                      appColors.onSurfaceHint,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                  // Roles
                                  RoleChips(roles: state.specialist.roles),
                                ],
                              ),

                              bottomWidget: IntrinsicHeight(
                                child: Row(
                                  children: <Widget>[
                                    if (PermissionHelper.hasPermission(
                                      PermissionKey.editTeamMember,
                                    ))
                                      _LinkAction(
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          color: appColors.primaryVariant,
                                        ),
                                        label: LocaleKeys.edit.tr(),
                                        onPressed: () {
                                          if (!isFunctionActionAccessible()) {
                                            return;
                                          }

                                          appRouter.push(
                                            SpecialistEditingRoute(
                                              specialist: context
                                                  .read<
                                                    SpecialistDetailsCubit
                                                  >()
                                                  .state
                                                  .specialist,
                                              onSpecialistUpdated: (User updatedUser) {
                                                context
                                                    .read<
                                                      SpecialistDetailsCubit
                                                    >()
                                                    .updateSpecialist(
                                                      specialist: updatedUser,
                                                    );
                                                GetIt.I<RefreshManager>()
                                                    .markMultipleStale(<
                                                      StaleKey
                                                    >[
                                                      StaleKey.specialists,
                                                      StaleKey.home,
                                                      StaleKey.contracts,
                                                      StaleKey
                                                          .reservationManagement,
                                                      StaleKey
                                                          .purchasesManagement,
                                                    ]);
                                                widget.onSpecialistUpdated
                                                    ?.call(updatedUser);
                                              },
                                            ),
                                          );
                                        },
                                      ),

                                    if (PermissionHelper.hasPermission(
                                          PermissionKey.editTeamMember,
                                        ) &&
                                        PermissionHelper.hasPermission(
                                          PermissionKey.manageTeamRoles,
                                        ))
                                      VerticalDivider(
                                        width: 1,
                                        thickness: 1,
                                        indent: 0,
                                        endIndent: 0,
                                        color: appColors.outline,
                                      ),

                                    if (PermissionHelper.hasPermission(
                                      PermissionKey.manageTeamRoles,
                                    ))
                                      _LinkAction(
                                        icon: Icon(
                                          FontAwesomeIcons.userShield,
                                          color: appColors.primaryVariant,
                                        ),
                                        label: LocaleKeys.manage_roles.tr(),
                                        onPressed: () {
                                          if (!isFunctionActionAccessible()) {
                                            return;
                                          }

                                          context.appRouter.push(
                                            RoleEditingRoute(
                                              specialist: state.specialist,
                                              preselectedRoles:
                                                  state.specialist.roles,
                                              onRoleUpdated:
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
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        kVerticalSpace,

                        // Working hours
                        if (state.specialist.roles.contains(
                          UserRole.specialist,
                        ))
                          _ActiveDataCard(
                            title: LocaleKeys.opening_hours.tr(),
                            subtitle: LocaleKeys.today.tr(),
                            actions: <Widget>[
                              if (PermissionHelper.hasPermission(
                                PermissionKey.editWorkingHours,
                              ))
                                BlocBuilder<
                                  OpeningHoursCubit,
                                  OpeningHoursState
                                >(
                                  builder:
                                      (
                                        BuildContext context,
                                        OpeningHoursState state,
                                      ) => _LinkAction(
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          color: appColors.primaryVariant,
                                        ),
                                        label: LocaleKeys.edit_opening_hours
                                            .tr(),
                                        onPressed: () {
                                          if (!isFunctionActionAccessible()) {
                                            return;
                                          }
                                          appRouter.push(
                                            OpeningHoursRoute(
                                              onWeekDaysChanged:
                                                  (List<WeekDay> weekDays) {
                                                    // Re-init the local OpeningHoursCubit so the specialist details reflect changes
                                                    try {
                                                      context
                                                          .read<
                                                            OpeningHoursCubit
                                                          >()
                                                          .init();
                                                    } catch (_) {
                                                      // If cubit is not available, ignore
                                                    }
                                                  },
                                            ),
                                          );
                                        },
                                      ),
                                ),
                            ],
                            child: BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                              buildWhen:
                                  (
                                    OpeningHoursState previous,
                                    OpeningHoursState current,
                                  ) =>
                                      previous.specialistWeekDays[state
                                                  .specialist
                                                  .id ??
                                              ''] !=
                                          current.specialistWeekDays[state
                                                  .specialist
                                                  .id ??
                                              ''] ||
                                      previous.weekDays != current.weekDays ||
                                      previous.isLoadingSpecialists !=
                                          current.isLoadingSpecialists ||
                                      previous.isLoadingSalon !=
                                          current.isLoadingSalon,
                              builder:
                                  (
                                    BuildContext context,
                                    OpeningHoursState hoursState,
                                  ) {
                                    final String specialistId =
                                        state.specialist.id ?? '';
                                    final List<WeekDay> weekDays =
                                        hoursState
                                            .specialistWeekDays[specialistId] ??
                                        hoursState.weekDays;
                                    final int todayIndex =
                                        DateTime.now().weekday % 7;
                                    final WeekDay today = weekDays.firstWhere(
                                      (WeekDay day) => day.index == todayIndex,
                                      orElse: () => const WeekDay(
                                        index: -1,
                                        name: '',
                                        periods: <Period>[],
                                        isOpen: false,
                                      ),
                                    );
                                    final bool isOpen =
                                        today.index != -1 &&
                                        today.isOpen &&
                                        today.periods.isNotEmpty;

                                    if (hoursState.isLoadingSpecialists ||
                                        hoursState.isLoadingSalon) {
                                      return const Skeletonizer(
                                        enabled: true,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text('00:00 - 00:00'),
                                          ],
                                        ),
                                      );
                                    }

                                    return isOpen
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: today.periods
                                                .map(
                                                  (Period period) => Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          bottom: 6,
                                                        ),
                                                    child: Text(
                                                      '${period.from.formatDateToTime(timeFormat: timeFormat)} - ${period.to.formatDateToTime(timeFormat: timeFormat)}',
                                                      style:
                                                          textTheme.bodyMedium,
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                          )
                                        : Text(
                                            LocaleKeys.closed.tr(),
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                                  color:
                                                      appColors.onSurfaceHint,
                                                ),
                                          );
                                  },
                            ),
                          ),

                        kVerticalSpace,

                        // Current contract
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
                            builder:
                                (
                                  BuildContext context,
                                  SpecialistDetailsState detailsState,
                                ) {
                                  final Contract? latestContract = detailsState
                                      .queryContracts
                                      ?.data
                                      .getActive;
                                  final bool isLoadingContracts =
                                      detailsState.queryContracts == null &&
                                      detailsState.moduleStatus.isLoading;

                                  return _ActiveDataCard(
                                    title: LocaleKeys.contract_details.tr(),
                                    bodyPadding: EdgeInsets.zero,
                                    actions: <Widget>[
                                      if (PermissionHelper.hasPermission(
                                        PermissionKey.manageTeamContracts,
                                      )) ...<Widget>[
                                        _LinkAction(
                                          icon: Icon(
                                            Icons.edit_outlined,
                                            color: appColors.primaryVariant,
                                          ),
                                          label: LocaleKeys.edit.tr(),
                                          onPressed: () {
                                            PremiumHelper.wrapMethodWithPremium(
                                              () async {
                                                if (!isFunctionActionAccessible()) {
                                                  return;
                                                }
                                                await appRouter.push<Contract?>(
                                                  NewContractRoute(
                                                    specialistId:
                                                        widget.specialist.id ??
                                                        '',
                                                    latestContract:
                                                        latestContract,
                                                    user:
                                                        detailsState.specialist,
                                                    onContractAdded:
                                                        (Contract contract) {
                                                      GetIt.I<RefreshManager>()
                                                          .markMultipleStale(<
                                                            StaleKey
                                                          >[
                                                            StaleKey.contracts,
                                                            StaleKey.home,
                                                          ]);
                                                      _onRefreshContracts();
                                                          context.showSuccessSnackBar(
                                                            message: LocaleKeys
                                                                .updated_successfully
                                                                .tr(),
                                                          );
                                                        },
                                                  ),
                                                );
                                              },
                                              context: context,
                                            );
                                          },
                                        ),

                                        // Deactivate contract
                                        if (latestContract != null &&
                                            latestContract.isActive)
                                          _LinkAction(
                                            icon: Icon(
                                              FontAwesomeIcons.fileCircleXmark,
                                              color: appColors.error,
                                            ),
                                            label: LocaleKeys.deactivate.tr(),
                                            onPressed: () {
                                              PremiumHelper.wrapMethodWithPremium(
                                                () async =>
                                                    _showDeleteContractConfirmation(
                                                      context: context,
                                                      elevatedButtonStyle:
                                                          elevatedButtonStyle,
                                                      textTheme: textTheme,
                                                      appColors: appColors,
                                                    ),
                                                context: context,
                                              );
                                            },
                                          ),
                                      ],
                                      _LinkAction(
                                        icon: Icon(
                                          Icons.history,
                                          color: appColors.primaryVariant,
                                        ),
                                        label: LocaleKeys.history.tr(),
                                        onPressed: () {
                                          PremiumHelper.wrapMethodWithPremium(
                                            context: context,
                                            () {
                                              if (!isFunctionActionAccessible()) {
                                                return;
                                              }
                                              appRouter.push(
                                                FinancialHistoryContractsStandaloneRoute(
                                                  user: detailsState.specialist,

                                                  onContractAdded: (Contract contract) {
                                                    // Update the details cubit and bubble up if needed
                                                    // use stored reference instead of reading from context
                                                    _detailsCubit.addContract(
                                                      contract,
                                                    );
                                                    widget.onContractAdded
                                                        ?.call(contract);
                                                  },
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                    child: isLoadingContracts
                                        ? CurrentContractSummary(
                                            contract: DummyData.contracts.first,
                                            currency: currency,
                                            timeFormat: timeFormat,
                                            dateFormat: dateFormat,
                                            isShimmer: true,
                                          )
                                        : latestContract == null
                                        ? Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 18,
                                            ),
                                            child: Text(
                                              LocaleKeys.no_details_until_now
                                                  .tr(),
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        appColors.onSurfaceHint,
                                                  ),
                                            ),
                                          )
                                        : CurrentContractSummary(
                                            contract: latestContract,
                                            currency: currency,
                                            timeFormat: timeFormat,
                                            dateFormat: dateFormat,
                                          ),
                                  );
                                },
                          ),
                        if (PermissionHelper.hasPermission(
                          PermissionKey.viewTeamContracts,
                        ))
                          kVerticalSpace,

                        if (PermissionHelper.hasPermission(
                          PermissionKey.viewTeamIncentivesDeductions,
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
                                    previous.queryIncentives !=
                                        current.queryIncentives ||
                                    previous.moduleStatus !=
                                        current.moduleStatus,
                            builder:
                                (
                                  BuildContext context,
                                  SpecialistDetailsState detailsState,
                                ) {
                                  final List<Incentive> incentives =
                                      detailsState.queryIncentives?.data
                                          .toList() ??
                                      <Incentive>[];
                                  final List<Incentive> activeIncentive =
                                      incentives
                                          .where(
                                            (Incentive incentive) =>
                                                !incentive.isCancelled &&
                                                !incentive.isExchanged,
                                          )
                                          .toList();
                                  final bool isLoadingIncentives =
                                      detailsState.queryIncentives == null &&
                                      detailsState.moduleStatus.isLoading;

                                  return _ActiveDataCard(
                                    title: LocaleKeys.bonuses_and_deductions
                                        .tr(),
                                    actions: <Widget>[
                                      if (isActive &&
                                          PermissionHelper.hasPermission(
                                            PermissionKey
                                                .manageTeamIncentivesDeductions,
                                          ))
                                        _LinkAction(
                                          icon: Icon(
                                            Icons.add,
                                            color: appColors.primaryVariant,
                                          ),
                                          label: LocaleKeys
                                              .add_incentive_or_deduction
                                              .tr(),
                                          onPressed: () async {
                                            PremiumHelper.wrapMethodWithPremium(
                                              context: context,
                                              () async {
                                                if (!isFunctionActionAccessible()) {
                                                  return;
                                                }
                                                await appRouter
                                                    .push(
                                                      NewIncentiveRoute(
                                                        specialistId:
                                                            detailsState
                                                                .specialist
                                                                .id ??
                                                            '',
                                                      ),
                                                    )
                                                    .then((dynamic _) {
                                                      GetIt.I<RefreshManager>()
                                                          .markMultipleStale(<
                                                            StaleKey
                                                          >[
                                                            StaleKey.incentives,
                                                            StaleKey.home,
                                                          ]);
                                                      _onRefreshIncentives();
                                                    });
                                              },
                                            );
                                          },
                                        ),
                                      _LinkAction(
                                        icon: Icon(
                                          Icons.history,
                                          color: appColors.primaryVariant,
                                        ),
                                        label: LocaleKeys.history.tr(),
                                        onPressed: () {
                                          if (!isFunctionActionAccessible()) {
                                            return;
                                          }
                                          appRouter.push(
                                            FinancialHistoryIncentivesStandaloneRoute(
                                              user: detailsState.specialist,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                    child: isLoadingIncentives
                                        ? IncentiveCard(
                                            key: const ValueKey<String>(
                                              'active_incentive_loading',
                                            ),
                                            user: detailsState.specialist,
                                            incentive:
                                                DummyData.incentives.first,
                                            currency: currency,
                                            dateFormat: dateFormat,
                                            timeFormat: timeFormat,
                                            isShimmer: true,
                                            padding: EdgeInsets.zero,
                                          )
                                        : activeIncentive.isEmpty
                                        ? Text(
                                            LocaleKeys
                                                .no_incentives_or_deductions_until_now
                                                .tr(),
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                                  color:
                                                      appColors.onSurfaceHint,
                                                ),
                                          )
                                        : Column(
                                            children: activeIncentive
                                                .map(
                                                  (
                                                    Incentive activeIncentive,
                                                  ) => Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 8.0,
                                                        ),
                                                    child: IncentiveCard(
                                                      user: detailsState
                                                          .specialist,
                                                      incentive:
                                                          activeIncentive,
                                                      currency: currency,
                                                      dateFormat: dateFormat,
                                                      timeFormat: timeFormat,
                                                      padding: EdgeInsets.zero,
                                                      onCancel:
                                                          !activeIncentive
                                                                  .isCancelled &&
                                                              PermissionHelper.hasPermission(
                                                                PermissionKey
                                                                    .manageTeamIncentivesDeductions,
                                                              )
                                                          ? () {
                                                              _showDeleteIncentiveConfirmation(
                                                                context:
                                                                    context,
                                                                incentive:
                                                                    activeIncentive,
                                                                textTheme:
                                                                    textTheme,
                                                                elevatedButtonStyle:
                                                                    elevatedButtonStyle,
                                                                appColors:
                                                                    appColors,
                                                              );
                                                            }
                                                          : null,
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                  );
                                },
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

class _LinkAction extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onPressed;

  const _LinkAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = context.appColors;

    return Expanded(
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: appColors.outline)),
          ),
          child: Row(
            spacing: 6,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              icon,
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveDataCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final EdgeInsetsGeometry? bodyPadding;
  final List<Widget> actions;

  const _ActiveDataCard({
    required this.title,
    required this.child,
    this.bodyPadding,
    this.subtitle,
    this.actions = const <Widget>[],
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppColors appColors = context.appColors;
    const BorderRadius radius = BorderRadius.all(Radius.circular(12));

    return Container(
      // padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: appColors.onPrimary,
        borderRadius: radius,
        border: Border.all(color: appColors.tooltipBorder, width: 1),
      ),
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(18.0, 18.0, 18.0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      subtitle!,
                      style: textTheme.bodySmall?.copyWith(
                        color: appColors.onSurfaceHint,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: bodyPadding ?? const EdgeInsets.symmetric(horizontal: 18),
            child: child,
          ),
          if (actions.isNotEmpty)
            Builder(
              builder: (BuildContext context) {
                final List<Widget> actionChildren = <Widget>[];
                for (int i = 0; i < actions.length; i++) {
                  actionChildren.add(actions[i]);
                  if (i != actions.length - 1) {
                    actionChildren.add(
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        indent: 0,
                        endIndent: 0,
                        color: appColors.outline,
                      ),
                    );
                  }
                }

                return IntrinsicHeight(child: Row(children: actionChildren));
              },
            ),
        ],
      ),
    );
  }
}
