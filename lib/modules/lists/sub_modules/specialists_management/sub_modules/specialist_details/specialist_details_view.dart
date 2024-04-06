import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/cubit/specialist_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/simple_table_row.dart';

@RoutePage()
class SpecialistDetailsView extends StatelessWidget {
  final User specialist;
  final Function(User)? onSpecialistUpdated;

  const SpecialistDetailsView({
    required this.specialist,
    this.onSpecialistUpdated,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;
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
    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;

    final AppServices appServices = GetIt.I<AppServices>();
    final Salon salon = appServices.salon!;

    bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
          action: FunctionAction.other,
          showSheet: true,
          context: context,
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.specialist_details.tr()),
        ),
        body: BlocProvider<SpecialistDetailsCubit>(
          create: (BuildContext context) => SpecialistDetailsCubit(
            UserRepository(
              userId: appServices.user?.id ?? '',
              salonId: salon.id ?? '',
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            ),
            specialist: specialist,
            isDemoMode: salon.status.isDemo,
          ),
          child: BlocBuilder<SpecialistDetailsCubit, SpecialistDetailsState>(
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
                                    previous.specialist != current.specialist,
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
                                    style: textTheme.bodyLarge
                                        ?.copyWith(color: kDarkWhiteColor500),
                                  ),
                                  trailing: Switch(
                                    value: state.specialist.role.isSupervisor,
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
                                              Either<ApiException, User> value,
                                            ) =>
                                                value.fold(
                                              (ApiException l) =>
                                                  context.showErrorSnackBar(
                                                message: l.message,
                                              ),
                                              (User r) =>
                                                  onSpecialistUpdated?.call(r),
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
                              ) =>
                                  InfoCard(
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
                                                .read<SpecialistDetailsCubit>()
                                                .state
                                                .specialist,
                                            onSpecialistUpdated:
                                                (User updatedUser) {
                                              context
                                                  .read<
                                                      SpecialistDetailsCubit>()
                                                  .updateSpecialist(
                                                    specialist: updatedUser,
                                                  );
                                              onSpecialistUpdated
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
                                            padding: const EdgeInsetsDirectional
                                                .only(
                                              start: 6,
                                            ),
                                            child: Text(
                                              LocaleKeys.edit.tr(),
                                              style:
                                                  textTheme.bodyLarge?.copyWith(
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
                                      specialist.email.isBlank ? null : 150,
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
                                            state.specialist.phoneNumber
                                                    ?.formatPhoneNumber ??
                                                '',
                                            textDirection: TextDirection.ltr,
                                          ),
                                          if (!specialist.email.isBlank)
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
                                      style: textTheme.bodyLarge
                                          ?.copyWith(color: Colors.black),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text:
                                              '${LocaleKeys.nationality.tr()}: ',
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kDarkWhiteColor400,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        TextSpan(
                                          text: state.specialist.nationality,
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
                                              '${LocaleKeys.service_time.tr()}: ',
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kDarkWhiteColor400,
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
                              ),
                            ),
                            kVerticalSpace,

                            // Contract info
                            BlocBuilder<SpecialistDetailsCubit,
                                SpecialistDetailsState>(
                              buildWhen: (
                                SpecialistDetailsState previous,
                                SpecialistDetailsState current,
                              ) =>
                                  previous.contracts != current.contracts,
                              builder: (
                                BuildContext context,
                                SpecialistDetailsState state,
                              ) {
                                final List<Contract> latestContracts =
                                    state.contracts.getActive();
                                final Contract? latestSalaryContract =
                                    latestContracts.salaryContract;
                                final Contract? latestPercentageContract =
                                    latestContracts.percentageContract;

                                final bool showSalary =
                                    latestSalaryContract != null;
                                final bool showPercentage =
                                    latestPercentageContract != null;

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
                                      latestContracts.isEmpty
                                          ? kEmptyWidget
                                          : GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                if (!isFunctionActionAccessible()) {
                                                  return;
                                                }
                                                await appRouter.push<Contract?>(
                                                  NewContractRoute(
                                                    specialistId:
                                                        specialist.id ?? '',

                                                    // Only active contracts
                                                    contractList: context
                                                        .read<
                                                            SpecialistDetailsCubit>()
                                                        .state
                                                        .contracts
                                                        .getActive(),

                                                    onContractAdded:
                                                        (Contract contract) {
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
                                    child: state.contracts.isEmpty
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
                                                padding:
                                                    const EdgeInsets.all(26),
                                                child: GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  onTap: () async {
                                                    if (!isFunctionActionAccessible()) {
                                                      return;
                                                    }
                                                    await appRouter
                                                        .push<Contract?>(
                                                      NewContractRoute(
                                                        specialistId:
                                                            specialist.id ?? '',

                                                        // Only active contracts
                                                        contractList: context
                                                            .read<
                                                                SpecialistDetailsCubit>()
                                                            .state
                                                            .contracts
                                                            .getActive(),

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
                                                    radius:
                                                        const Radius.circular(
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
                                                title: LocaleKeys.contract_type
                                                    .tr(),
                                                value: state.contracts.last.type
                                                        ?.name
                                                        .tr() ??
                                                    LocaleKeys.not_exist.tr(),
                                              ),

                                              // Salary. Shows if the type of contract is
                                              // salary_percentage_of_income or salary_only
                                              if (showSalary)
                                                SimpleTableRow(
                                                  title: LocaleKeys.salary.tr(),
                                                  value:
                                                      '${latestSalaryContract.amount.toCurrency} ${LocaleKeys.sar.tr()}',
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
                                                      '${(latestPercentageContract.amount) * 100}%',
                                                  isDark: !showSalary,
                                                ),

                                              // Created date
                                              SimpleTableRow(
                                                title:
                                                    LocaleKeys.created_at.tr(),
                                                value:
                                                    '${latestContracts.first.createdTime.formatDateToTime()} | ${latestContracts.first.createdTime.formatDate()}',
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
                                    previous.incentives != current.incentives,
                                builder: (
                                  BuildContext context,
                                  SpecialistDetailsState state,
                                ) =>
                                    Column(
                                  children: <Widget>[
                                    if (state.incentives.isEmpty) ...<Widget>[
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
                                      ...state.incentives.map(
                                        (Incentive incentive) => CustomListTile(
                                          selectable: false,
                                          padding: const EdgeInsets.only(
                                            bottom: 14,
                                          ),
                                          title: Text(
                                            incentive.isIncentive
                                                ? LocaleKeys.incentive.tr()
                                                : LocaleKeys.deduction.tr(),
                                            style: infoTitleStyle,
                                          ),
                                          subTitle1: RichText(
                                            text: TextSpan(
                                              style:
                                                  textTheme.bodyLarge?.copyWith(
                                                color: Colors.black,
                                              ),
                                              children: <TextSpan>[
                                                TextSpan(
                                                  text:
                                                      '${LocaleKeys.the_amount.tr()}: ',
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor400,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      '${incentive.amount.toCurrency} ${LocaleKeys.sar.tr()}',
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),

                                                // space
                                                const TextSpan(
                                                  text: '     ',
                                                  style: TextStyle(
                                                    color: kWhiteColor300,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),

                                                // Service time
                                                TextSpan(
                                                  text:
                                                      '${LocaleKeys.exchange_date.tr()}: ',
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor400,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: incentive.exchangeDate
                                                      .formatDate(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          trailing: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () {
                                              if (!isFunctionActionAccessible()) {
                                                return;
                                              }
                                              bool isLoading = false;

                                              /// Show confirmation bottom sheet before send request to API.
                                              /// Return true if the user confirm the action, otherwise return false.
                                              CustomBottomSheet.show(
                                                context,
                                                height: 350,
                                                widget: Column(
                                                  children: <Widget>[
                                                    const Spacer(),
                                                    // Remove asset image
                                                    Image.asset(
                                                      AppStrings.emptyBoxImage,
                                                      height: 130,
                                                      width: 130,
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

                                                    // Description
                                                    // Padding(
                                                    //   padding: const EdgeInsets.only(top: 12.0),
                                                    //   child: Text(
                                                    //     LocaleKeys.are_you_sure_description.tr(),
                                                    //     style: textTheme.headlineSmall,
                                                    //   ),
                                                    // ),
                                                    const Spacer(),

                                                    // Buttons
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                        top: 12.0,
                                                      ),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: <Widget>[
                                                          // Confirm button
                                                          Expanded(
                                                            child:
                                                                IndicatorButton(
                                                              onPressed: () async => context
                                                                  .read<
                                                                      SpecialistDetailsCubit>()
                                                                  .removeIncentive(
                                                                    incentive,
                                                                  ),
                                                              isLoading:
                                                                  isLoading,
                                                              // onLoadingText: LocaleKeys.deleting.tr(),
                                                              // style:
                                                              //     elevatedButtonStyle
                                                              //         ?.copyWith(
                                                              //   backgroundColor:
                                                              //       MaterialStateProperty
                                                              //           .all(
                                                              //     kRedColor,
                                                              //   ),
                                                              // ),
                                                              text: LocaleKeys
                                                                  .yes_delete
                                                                  .tr(),
                                                            ),
                                                          ),
                                                          kHorizontalSpace,

                                                          // Undo button
                                                          Expanded(
                                                            child:
                                                                ElevatedButton(
                                                              onPressed: () =>
                                                                  Navigator.of(
                                                                context,
                                                              ).pop(
                                                                false,
                                                              ),
                                                              style:
                                                                  elevatedButtonStyle
                                                                      ?.copyWith(
                                                                shape:
                                                                    MaterialStateProperty
                                                                        .all(
                                                                  RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                      kRadius,
                                                                    ),
                                                                    side:
                                                                        const BorderSide(
                                                                      color:
                                                                          kWhiteColor300,
                                                                    ),
                                                                  ),
                                                                ),
                                                                backgroundColor:
                                                                    MaterialStateProperty
                                                                        .all(
                                                                  kTransparent,
                                                                ),
                                                              ),
                                                              child: Text(
                                                                LocaleKeys.undo
                                                                    .tr(),
                                                                style: elevatedButtonStyle
                                                                    ?.textStyle
                                                                    ?.resolve(
                                                                      MaterialState
                                                                          .values
                                                                          .toSet(),
                                                                    )
                                                                    ?.copyWith(
                                                                      color:
                                                                          kDarkWhiteColor500,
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
                                              );
                                            },
                                            child: const Icon(
                                              Icons.delete_outline,
                                              color: kRedColor,
                                            ),
                                          ),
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
                                                  state.specialist.id ?? '',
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
                                                  MainAxisAlignment.center,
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
                                                    style: textTheme.titleLarge
                                                        ?.copyWith(
                                                      color: kPrimaryColor,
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
                                ),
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
                                    previous.contracts != current.contracts,
                                builder: (
                                  BuildContext context,
                                  SpecialistDetailsState state,
                                ) =>
                                    state.contracts.isEmpty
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
                                                  AppStrings
                                                      .contractChangesImage,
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
                                              ...List<Widget>.generate(
                                                  state.contracts.length,
                                                  (int index) {
                                                final Contract contract =
                                                    state.contracts[
                                                        state.contracts.length -
                                                            index -
                                                            1];
                                                // TODO: handle previous contract
                                                final Contract?
                                                    previousContract = state
                                                        .contracts
                                                        .getPrevious(contract);

                                                logger.i(
                                                  'previousContract: $previousContract',
                                                );
                                                logger.i('contract: $contract');

                                                return InfoCard(
                                                  titleBackgroundColor:
                                                      kPrimaryColor50,
                                                  margin: EdgeInsets.fromLTRB(
                                                    16,
                                                    state.contracts.last ==
                                                            contract
                                                        ? 16
                                                        : 0,
                                                    16,
                                                    16,
                                                  ),
                                                  title: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: <Widget>[
                                                      // Created date & time
                                                      Text(
                                                        '${contract.createdTime.formatDate()} | ${contract.createdTime.formatDateToTime()}',
                                                      ),

                                                      // Contract type
                                                      Text(
                                                        contract.type?.name
                                                                .tr() ??
                                                            '',
                                                      ),
                                                    ],
                                                  ),
                                                  body: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      // Before
                                                      Expanded(
                                                        flex: 2,
                                                        child:
                                                            previousContract ==
                                                                    null
                                                                ? Text(
                                                                    LocaleKeys
                                                                        .no_previous_contract_changes
                                                                        .tr(),
                                                                    style: textTheme
                                                                        .titleSmall,
                                                                    maxLines: 3,
                                                                  )
                                                                : Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: <Widget>[
                                                                      Padding(
                                                                        padding:
                                                                            contractTextPadding,
                                                                        child:
                                                                            Text(
                                                                          LocaleKeys
                                                                              .before_change
                                                                              .tr(),
                                                                          style: textTheme
                                                                              .bodyLarge
                                                                              ?.copyWith(
                                                                            color:
                                                                                kDarkWhiteColor400,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      if (previousContract
                                                                          .isSalaryOnly)
                                                                        Padding(
                                                                          padding:
                                                                              contractTextPadding,
                                                                          child:
                                                                              Text(
                                                                            '${previousContract.amount.toCurrency} ${LocaleKeys.sar.tr()}',
                                                                            style:
                                                                                textTheme.titleSmall?.copyWith(
                                                                              fontWeight: FontWeight.w400,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      if (previousContract
                                                                          .isPercentageOnly)
                                                                        Padding(
                                                                          padding:
                                                                              contractTextPadding,
                                                                          child:
                                                                              Text(
                                                                            '${previousContract.amount * 100}%',
                                                                            style:
                                                                                textTheme.titleSmall?.copyWith(
                                                                              fontWeight: FontWeight.w400,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  ),
                                                      ),

                                                      // Arrow image
                                                      Expanded(
                                                        flex: 2,
                                                        child: Image.asset(
                                                          AppStrings
                                                              .doubleArrowImage,
                                                          height: 24,
                                                          width: 24,
                                                        ),
                                                      ),

                                                      // After
                                                      Expanded(
                                                        flex: 3,
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: <Widget>[
                                                            Padding(
                                                              padding:
                                                                  contractTextPadding,
                                                              child: Text(
                                                                LocaleKeys
                                                                    .after_change
                                                                    .tr(),
                                                                style: textTheme
                                                                    .bodyLarge
                                                                    ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor400,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                ),
                                                              ),
                                                            ),
                                                            if (contract
                                                                .isSalaryOnly)
                                                              Padding(
                                                                padding:
                                                                    contractTextPadding,
                                                                child: Text(
                                                                  '${contract.amount.toCurrency} ${LocaleKeys.sar.tr()}',
                                                                  style: textTheme
                                                                      .titleSmall
                                                                      ?.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ),
                                                            if (contract
                                                                .isPercentageOnly)
                                                              Padding(
                                                                padding:
                                                                    contractTextPadding,
                                                                child: Text(
                                                                  '${contract.amount * 100}%',
                                                                  style: textTheme
                                                                      .titleSmall
                                                                      ?.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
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
                                                      specialistId:
                                                          specialist.id ?? '',
                                                      allContracts:
                                                          state.contracts,
                                                      allIncentives:
                                                          state.incentives,
                                                    ),
                                                  );
                                                },
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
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
                                                      LocaleKeys.show_more.tr(),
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
                                          ),
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ),
      ),
    );
  }
}
