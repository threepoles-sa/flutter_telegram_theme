import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/cubit/specialist_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:salon_template/widgets/incentive_card.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/contract_record.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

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
    final TextStyle? emptyListDescriptionTextStyle =
        textTheme.titleMedium?.copyWith(
      color: kGrayColor500,
      fontWeight: FontWeight.w400,
    );
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;
    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.specialist_details.tr()),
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
                isDemoMode: salon.status.isDemo,
              ),
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState,
              Tuple3<String, String, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple3<String, String, Currency?>(
              state.userPreferences.timeFormat,
              state.userPreferences.dateFormat,
              state.salonSettings?.currency,
            ),
            builder: (
              BuildContext context,
              Tuple3<String, String, Currency?> settings,
            ) {
              final String timeFormat = settings.value1;
              final String dateFormat = settings.value2;

              final String currency =
                  settings.value3?.symbol ?? settings.value3?.code ?? '';

              return BlocBuilder<SpecialistDetailsCubit,
                  SpecialistDetailsState>(
                buildWhen: (
                  SpecialistDetailsState previous,
                  SpecialistDetailsState current,
                ) =>
                    previous.moduleStatus != current.moduleStatus ||
                    previous.requestStatus != current.requestStatus,
                builder: (BuildContext context, SpecialistDetailsState state) =>
                    state.moduleStatus.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              12,
                              16,
                              12,
                              180,
                            ),
                            child: Column(
                              children: <Widget>[
                                // Supervision switch
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: BlocBuilder<SpecialistDetailsCubit,
                                      SpecialistDetailsState>(
                                    buildWhen: (
                                      SpecialistDetailsState previous,
                                      SpecialistDetailsState current,
                                    ) =>
                                        previous.specialist !=
                                        current.specialist,
                                    builder: (
                                      BuildContext context,
                                      SpecialistDetailsState state,
                                    ) =>
                                        ListTile(
                                      tileColor: kTransparent,
                                      shape: InputBorder.none,
                                      leading: Image.asset(
                                        AppStrings.crown,
                                      ),
                                      title: Text(
                                        LocaleKeys.supervisor.tr(),
                                        style: textTheme.titleMedium,
                                      ),
                                      subtitle: Text(
                                        LocaleKeys.what_is_supervision.tr(),
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                      trailing: Switch(
                                        value:
                                            state.specialist.role.isSupervisor,
                                        onChanged: (bool value) {
                                          if (!isFunctionActionAccessible()) {
                                            return;
                                          }
                                          context
                                              .read<SpecialistDetailsCubit>()
                                              .changeSupervisorStatus(
                                                isSupervisor: value,
                                              )
                                              .then(
                                                (
                                                  Either<ApiException, User>
                                                      value,
                                                ) =>
                                                    value.fold(
                                                  (ApiException l) =>
                                                      context.showErrorSnackBar(
                                                    message: l.message,
                                                  ),
                                                  (User r) => widget
                                                      .onSpecialistUpdated
                                                      ?.call(r),
                                                ),
                                              );
                                        },
                                      ),
                                    ),
                                  ),
                                ),

                                // Specialist info
                                BlocBuilder<SpecialistDetailsCubit,
                                    SpecialistDetailsState>(
                                  buildWhen: (
                                    SpecialistDetailsState previous,
                                    SpecialistDetailsState current,
                                  ) =>
                                      previous.specialist != current.specialist,
                                  builder: (
                                    BuildContext context,
                                    SpecialistDetailsState state,
                                  ) {
                                    final User specialist = state.specialist;
                                    return InfoCard(
                                      title: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text(
                                            LocaleKeys.specialist_data.tr(),
                                            style: infoTitleStyle,
                                          ),

                                          // Edit specialists button
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () async {
                                              if (!isFunctionActionAccessible()) {
                                                return;
                                              }

                                              await appRouter.push(
                                                SpecialistEditingRoute(
                                                  specialist: context
                                                      .read<
                                                          SpecialistDetailsCubit>()
                                                      .state
                                                      .specialist,
                                                  onSpecialistUpdated:
                                                      (User updatedUser) {
                                                    context
                                                        .read<
                                                            SpecialistDetailsCubit>()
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
                                                  color: kDarkWhiteColor400,
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsetsDirectional
                                                          .only(
                                                    start: 6,
                                                  ),
                                                  child: Text(
                                                    LocaleKeys.edit.tr(),
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      bodyPadding: EdgeInsets.zero,
                                      body: CustomListTile(
                                        selectable: false,
                                        borderColor: kTransparent,
                                        leadingHeight:
                                            widget.specialist.email.isBlank
                                                ? null
                                                : 150,
                                        image: state.specialist.imgUrl.isBlank
                                            ? kPersonPlaceholder.image
                                            : CachedNetworkImageProvider(
                                                state.specialist.imgUrl ?? '',
                                              ),
                                        title: Text(
                                          state.specialist.name,
                                          style: textTheme.titleLarge,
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
                                                          (specialist
                                                                  .phoneNumber ??
                                                              ''))
                                                      .formatPhoneNumber,
                                                  textDirection:
                                                      TextDirection.ltr,
                                                ),
                                                if (!widget
                                                    .specialist.email.isBlank)
                                                  Text(
                                                    state.specialist.email ??
                                                        '',
                                                    textDirection:
                                                        TextDirection.ltr,
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        subTitle2: RichText(
                                          text: TextSpan(
                                            style: textTheme.bodyLarge
                                                ?.copyWith(color: Colors.black),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text:
                                                    '${LocaleKeys.nationality.tr()}: ',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor400,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              TextSpan(
                                                text: state.specialist
                                                        .getNationality(
                                                      context,
                                                    ) ??
                                                    state.specialist
                                                        .nationality ??
                                                    '',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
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
                                                    '${LocaleKeys.service_time.tr()}: ',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor400,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    '${state.specialist.aveTime} ${LocaleKeys.minute_symbol.tr()}',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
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

                                // Contract info
                                BlocBuilder<SpecialistDetailsCubit,
                                    SpecialistDetailsState>(
                                  buildWhen: (
                                    SpecialistDetailsState previous,
                                    SpecialistDetailsState current,
                                  ) =>
                                      previous.queryContracts !=
                                          current.queryContracts ||
                                      previous.moduleStatus !=
                                          current.moduleStatus,
                                  builder: (
                                    BuildContext context,
                                    SpecialistDetailsState state,
                                  ) {
                                    final List<Contract> contracts =
                                        state.queryContracts.data.toList();
                                    final Contract? latestContract =
                                        state.queryContracts.data.firstOrNull;

                                    final bool showSalary =
                                        !(latestContract?.isPercentageOnly ??
                                            true);
                                    final bool showPercentage =
                                        !(latestContract?.isSalaryOnly ?? true);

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
                                          latestContract == null
                                              ? kEmptyWidget
                                              : GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  onTap: () async {
                                                    if (!isFunctionActionAccessible()) {
                                                      return;
                                                    }
                                                    await appRouter
                                                        .push<Contract?>(
                                                      NewContractRoute(
                                                        specialistId: widget
                                                                .specialist
                                                                .id ??
                                                            '',

                                                        // Only active contract
                                                        latestContract:
                                                            latestContract,
                                                        onContractAdded: (
                                                          Contract contract,
                                                        ) {
                                                          context
                                                              .read<
                                                                  SpecialistDetailsCubit>()
                                                              .addContract(
                                                                contract,
                                                              );
                                                          context
                                                              .showSuccessSnackBar(
                                                            message: LocaleKeys
                                                                .updated_successfully
                                                                .tr(),
                                                          );
                                                        },
                                                      ),
                                                    );
                                                  },
                                                  child: Row(
                                                    children: <Widget>[
                                                      const Icon(
                                                        Icons.edit_outlined,
                                                        color:
                                                            kDarkWhiteColor400,
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsetsDirectional
                                                                .only(
                                                          start: 6,
                                                        ),
                                                        child: Text(
                                                          LocaleKeys.edit.tr(),
                                                          style: textTheme
                                                              .bodyLarge
                                                              ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor400,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                        ],
                                      ),
                                      bodyPadding: EdgeInsets.zero,
                                      body: Center(
                                        child: contracts.isEmpty
                                            ? Column(
                                                children: <Widget>[
                                                  // Contract asset image
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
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
                                                    LocaleKeys
                                                        .no_details_until_now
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
                                                    padding:
                                                        const EdgeInsets.all(
                                                      26,
                                                    ),
                                                    child: GestureDetector(
                                                      behavior: HitTestBehavior
                                                          .opaque,
                                                      onTap: () async {
                                                        if (!isFunctionActionAccessible()) {
                                                          return;
                                                        }
                                                        await appRouter
                                                            .push<Contract?>(
                                                          NewContractRoute(
                                                            specialistId: widget
                                                                    .specialist
                                                                    .id ??
                                                                '',

                                                            // Only active contracts
                                                            latestContract:
                                                                latestContract,

                                                            onContractAdded: (
                                                              Contract contract,
                                                            ) {
                                                              context
                                                                  .read<
                                                                      SpecialistDetailsCubit>()
                                                                  .addContract(
                                                                    contract,
                                                                  );
                                                              context
                                                                  .showSuccessSnackBar(
                                                                message: LocaleKeys
                                                                    .updated_successfully
                                                                    .tr(),
                                                              );
                                                            },
                                                          ),
                                                        );
                                                      },
                                                      child: DottedBorder(
                                                        borderType:
                                                            BorderType.RRect,
                                                        radius: const Radius
                                                            .circular(
                                                          kRadius,
                                                        ),
                                                        dashPattern: const <double>[
                                                          8,
                                                          10,
                                                        ],
                                                        color: kPrimaryColor,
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
                                                                    kPrimaryColor,
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsetsDirectional
                                                                        .only(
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
                                                                        kPrimaryColor,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Column(
                                                children: <Widget>[
                                                  // Contract type
                                                  SimpleTableRow(
                                                    title: LocaleKeys
                                                        .contract_type
                                                        .tr(),
                                                    value: latestContract
                                                        ?.type.name
                                                        .tr(),
                                                  ),

                                                  // Salary. Shows if the type of contract is
                                                  // salary_percentage_of_income or salary_only
                                                  if (showSalary)
                                                    SimpleTableRow(
                                                      title: LocaleKeys.salary
                                                          .tr(),
                                                      valueWidget: MoneyText(
                                                        currency: currency,
                                                        value: latestContract
                                                                ?.salary ??
                                                            0,
                                                      ),
                                                      isDark: true,
                                                    ),

                                                  // Percentage. Shows if the type of contract is
                                                  // salary_percentage_of_income or percentage_only
                                                  if (showPercentage)
                                                    SimpleTableRow(
                                                      title: LocaleKeys
                                                          .percentage_only
                                                          .tr(),
                                                      value:
                                                          '${(latestContract?.percentage ?? 0) * 100}%',
                                                      isDark: !showSalary,
                                                    ),

                                                  // Created date
                                                  SimpleTableRow(
                                                    title: LocaleKeys.created_at
                                                        .tr(),
                                                    value:
                                                        '${latestContract?.createdTime.formatDateToTime(timeFormat: timeFormat)} | ${latestContract?.createdTime.formatDate(dateFormat: dateFormat)}',
                                                    isDark: showPercentage &&
                                                        showSalary,
                                                  ),
                                                ],
                                              ),
                                      ),
                                    );
                                  },
                                ),
                                kVerticalSpace,

                                // Incentives & Deductions history
                                InfoCard(
                                  title: Text(
                                    LocaleKeys.incentive_or_deduction.tr(),
                                    style: infoTitleStyle,
                                  ),
                                  // contentPadding: EdgeInsets.zero,
                                  body: BlocBuilder<SpecialistDetailsCubit,
                                      SpecialistDetailsState>(
                                    buildWhen: (
                                      SpecialistDetailsState previous,
                                      SpecialistDetailsState current,
                                    ) =>
                                        previous.queryIncentives !=
                                            current.queryIncentives ||
                                        previous.moduleStatus !=
                                            current.moduleStatus,
                                    builder: (
                                      BuildContext context,
                                      SpecialistDetailsState state,
                                    ) {
                                      final List<Incentive> incentives =
                                          state.queryIncentives.data.toList();
                                      return Column(
                                        children: <Widget>[
                                          if (incentives.isEmpty) ...<Widget>[
                                            // Incentive asset image
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                              style:
                                                  emptyListDescriptionTextStyle,
                                              textAlign: TextAlign.center,
                                            ),
                                            kVerticalSpace,
                                          ] else
                                            ...incentives.map(
                                              (Incentive incentive) =>
                                                  IncentiveCard(
                                                key: ValueKey<String>(
                                                  incentive.id ?? '',
                                                ),
                                                incentive: incentive,
                                                currency: currency,
                                                dateFormat: dateFormat,
                                                trailing:
                                                    currentUser.role.isAdmin &&
                                                            !incentive
                                                                .isCancelled
                                                        ? GestureDetector(
                                                            behavior:
                                                                HitTestBehavior
                                                                    .opaque,
                                                            onTap: () {
                                                              /// Show confirmation bottom sheet before send request to API.
                                                              /// Return true if the user confirm the action, otherwise return false.
                                                              bool isLoading =
                                                                  false;
                                                              CustomBottomSheet
                                                                  .show(
                                                                context,
                                                                height: 350,
                                                                widget: (
                                                                  BuildContext
                                                                      sheetContext,
                                                                ) =>
                                                                    StatefulBuilder(
                                                                  builder: (
                                                                    BuildContext
                                                                        sheetContext,
                                                                    setState,
                                                                  ) =>
                                                                      Column(
                                                                    children: <Widget>[
                                                                      const Spacer(),
                                                                      // Remove asset image
                                                                      Image
                                                                          .asset(
                                                                        AppStrings
                                                                            .emptyBoxImage,
                                                                        height:
                                                                            130,
                                                                        width:
                                                                            130,
                                                                      ),
                                                                      kVerticalSpace,

                                                                      // Title
                                                                      Text(
                                                                        LocaleKeys
                                                                            .are_you_sure_to_delete
                                                                            .tr(),
                                                                        style: textTheme
                                                                            .headlineMedium
                                                                            ?.copyWith(
                                                                          fontWeight:
                                                                              FontWeight.w500,
                                                                        ),
                                                                      ),

                                                                      const Spacer(),

                                                                      // Buttons
                                                                      Padding(
                                                                        padding:
                                                                            const EdgeInsets.only(
                                                                          top:
                                                                              12.0,
                                                                        ),
                                                                        child:
                                                                            Row(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.spaceBetween,
                                                                          children: <Widget>[
                                                                            // Confirm button
                                                                            Expanded(
                                                                              child: IndicatorButton(
                                                                                isLoading: isLoading,
                                                                                text: LocaleKeys.yes_delete.tr(),
                                                                                onLoadingText: LocaleKeys.deleting.tr(),
                                                                                bgColor: kRedColor,
                                                                                onPressed: () {
                                                                                  setState(
                                                                                    () => isLoading = true,
                                                                                  );
                                                                                  context.read<SpecialistDetailsCubit>().cancelIncentive(incentive).then((
                                                                                    Either<String, Incentive> value,
                                                                                  ) {
                                                                                    setState(() => isLoading = false);
                                                                                    return value.fold((String l) {
                                                                                      CustomSnackBar.error(context, message: l);
                                                                                    }, (Incentive r) {
                                                                                      CustomSnackBar.successful(context, message: LocaleKeys.successfully_confirmed.tr());
                                                                                      Navigator.of(sheetContext).pop();
                                                                                    });
                                                                                  });
                                                                                },
                                                                              ),
                                                                            ),
                                                                            kHorizontalSpace,

                                                                            // Undo button
                                                                            Expanded(
                                                                              child: ElevatedButton(
                                                                                onPressed: () => Navigator.of(
                                                                                  sheetContext,
                                                                                ).pop(),
                                                                                style: elevatedButtonStyle?.copyWith(
                                                                                  shape: WidgetStateProperty.all(
                                                                                    RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(
                                                                                        kRadius,
                                                                                      ),
                                                                                      side: const BorderSide(
                                                                                        color: kWhiteColor300,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  backgroundColor: WidgetStateProperty.all(
                                                                                    kTransparent,
                                                                                  ),
                                                                                ),
                                                                                child: Text(
                                                                                  LocaleKeys.undo.tr(),
                                                                                  style: elevatedButtonStyle?.textStyle
                                                                                      ?.resolve(
                                                                                        WidgetState.values.toSet(),
                                                                                      )
                                                                                      ?.copyWith(
                                                                                        color: kDarkWhiteColor500,
                                                                                      ),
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
                                                            },
                                                            child: const Icon(
                                                              Icons
                                                                  .delete_outline,
                                                              color: kRedColor,
                                                            ),
                                                          )
                                                        : null,
                                              ),
                                            ),

                                          // Add incentive or deduction button
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 14,
                                            ),
                                            child: GestureDetector(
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
                                                    onIncentiveAdded: (
                                                      Incentive incentive,
                                                    ) =>
                                                        context
                                                            .read<
                                                                SpecialistDetailsCubit>()
                                                            .addIncentive(
                                                              incentive,
                                                            ),
                                                  ),
                                                );
                                              },
                                              child: DottedBorder(
                                                borderType: BorderType.RRect,
                                                radius: const Radius.circular(
                                                  kRadius,
                                                ),
                                                dashPattern: const <double>[
                                                  8,
                                                  10,
                                                ],
                                                color: kPrimaryColor,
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
                                                        color: kPrimaryColor,
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsetsDirectional
                                                                .only(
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
                                                                kPrimaryColor,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                kVerticalSpace,

                                // Contract changes history
                                InfoCard(
                                  bodyPadding: EdgeInsets.zero,
                                  title: Text(
                                    LocaleKeys.contract_changes.tr(),
                                    style: infoTitleStyle,
                                  ),
                                  body: BlocBuilder<SpecialistDetailsCubit,
                                      SpecialistDetailsState>(
                                    buildWhen: (
                                      SpecialistDetailsState previous,
                                      SpecialistDetailsState current,
                                    ) =>
                                        previous.queryContracts !=
                                            current.queryContracts ||
                                        previous.queryIncentives !=
                                            current.queryIncentives,
                                    builder: (
                                      BuildContext context,
                                      SpecialistDetailsState state,
                                    ) {
                                      final List<Contract> contracts =
                                          state.queryContracts.data.toList();
                                      return contracts.isEmpty
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                // Contract asset image
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    top: 22.0,
                                                    bottom: 16.0,
                                                  ),
                                                  child: Image.asset(
                                                    AppStrings
                                                        .contractChangesImage,
                                                    height: 100,
                                                    width: 100,
                                                  ),
                                                ),

                                                // No contract changes history
                                                Text(
                                                  LocaleKeys
                                                      .no_changes_until_now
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
                                                ...contracts
                                                    .map((Contract contract) {
                                                  final Contract?
                                                      previousContract =
                                                      contracts
                                                          .getNext(contract);

                                                  return ContractRecord(
                                                    contract: contract,
                                                    previousContract:
                                                        previousContract,
                                                    margin: EdgeInsets.fromLTRB(
                                                      16,
                                                      contracts.last == contract
                                                          ? 16
                                                          : 0,
                                                      16,
                                                      16,
                                                    ),
                                                    contractTextPadding:
                                                        contractTextPadding,
                                                    currency: currency,
                                                  );
                                                }),

                                                // Show more button
                                                GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  onTap: () {
                                                    if (!isFunctionActionAccessible()) {
                                                      return;
                                                    }
                                                    appRouter.push(
                                                      FinancialHistoryRoute(
                                                        specialistId: widget
                                                                .specialist
                                                                .id ??
                                                            '',
                                                        initQueryContracts:
                                                            state
                                                                .queryContracts,
                                                        initQueryIncentives:
                                                            state
                                                                .queryIncentives,
                                                        onIncentiveUpdated: (
                                                          Incentive incentive,
                                                        ) {
                                                          context
                                                              .read<
                                                                  SpecialistDetailsCubit>()
                                                              .updateIncentive(
                                                                incentive,
                                                              );
                                                        },
                                                      ),
                                                    );
                                                  },
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: <Widget>[
                                                      const Padding(
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .only(end: 6),
                                                        child: Icon(
                                                          Icons.add,
                                                          color: kPrimaryColor,
                                                        ),
                                                      ),
                                                      Text(
                                                        LocaleKeys.show_more
                                                            .tr(),
                                                        style: textTheme
                                                            .titleLarge
                                                            ?.copyWith(
                                                          color: kPrimaryColor,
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
                                  ),
                                ),
                              ],
                            ),
                          ),
              );
            },
          ),
        ),
      ),
    );
  }
}
