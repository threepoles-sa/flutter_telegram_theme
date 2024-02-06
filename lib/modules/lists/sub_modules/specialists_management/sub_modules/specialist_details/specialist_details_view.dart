import 'package:auto_route/annotations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/double_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/cubit/specialist_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/simple_table_row.dart';

@RoutePage()
class SpecialistDetailsView extends StatelessWidget {
  final User specialist;

  const SpecialistDetailsView({required this.specialist, super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;
    final TextStyle? infoTitleStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );
    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.specialist_details.tr()),
        ),
        body: BlocProvider<SpecialistDetailsCubit>(
          create: (BuildContext context) => SpecialistDetailsCubit(
            specialist: specialist,
          ),
          child: BlocBuilder<SpecialistDetailsCubit, SpecialistDetailsState>(
            buildWhen: (
              SpecialistDetailsState previous,
              SpecialistDetailsState current,
            ) =>
                previous.moduleStatus != current.moduleStatus,
            builder: (BuildContext context, SpecialistDetailsState state) {
              final Contract? latestContract =
                  state.contracts.isNotEmpty ? state.contracts.last : null;

              final bool showSalary = (latestContract?.isSalaryOnly ?? false) ||
                  (latestContract?.isSalaryAndPercentage ?? false);
              final bool showPercentage =
                  (latestContract?.isPercentageOnly ?? false) ||
                      (latestContract?.isSalaryAndPercentage ?? false);

              return state.moduleStatus.isLoading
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
                                  value: state.specialist.isSupervisor,
                                  onChanged: (bool value) {
                                    context
                                        .read<SpecialistDetailsCubit>()
                                        .changeSupervisorStatus(value);
                                  },
                                ),
                              ),
                            ),
                          ),

                          // Specialist info
                          InfoCard(
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  LocaleKeys.specialist_data.tr(),
                                  style: infoTitleStyle,
                                ),

                                // Edit specialists button
                                GestureDetector(
                                  onTap: () => context.appRouter.push(
                                    SpecialistEditingRoute(
                                      specialist: context
                                          .read<SpecialistDetailsCubit>()
                                          .state
                                          .specialist,
                                    ),
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      const Icon(
                                        Icons.edit_outlined,
                                        color: kDarkWhiteColor400,
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                          start: 6,
                                        ),
                                        child: Text(
                                          LocaleKeys.edit.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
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
                                  Text(
                                    state.specialist.phoneNumber
                                            ?.formatPhoneNumber ??
                                        '',
                                    textDirection: TextDirection.ltr,
                                  ),
                                ],
                              ),
                              subTitle2: RichText(
                                text: TextSpan(
                                  style: textTheme.bodyLarge
                                      ?.copyWith(color: Colors.black),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: '${LocaleKeys.nationality.tr()}: ',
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
                                      text: '${LocaleKeys.service_time.tr()}: ',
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
                          kVerticalSpace,

                          // Contract info
                          InfoCard(
                            title: Text(
                              LocaleKeys.contract_details.tr(),
                              style: infoTitleStyle,
                            ),
                            bodyPadding: EdgeInsets.zero,
                            body: Column(
                              children: <Widget>[
                                // Contract type
                                SimpleTableRow(
                                  title: LocaleKeys.contract_type.tr(),
                                  value: state.contracts.last?.type?.tr() ??
                                      LocaleKeys.not_exist.tr(),
                                ),

                                // Salary. Shows if the type of contract is
                                // salary_percentage_of_income or salary_only
                                if (showSalary)
                                  SimpleTableRow(
                                    title: LocaleKeys.salary.tr(),
                                    value: latestContract?.salary == null
                                        ? LocaleKeys.not_exist.tr()
                                        : '${latestContract?.salary!.toCurrency} ${LocaleKeys.sar.tr()}',
                                    isDark: true,
                                  ),

                                // Percentage. Shows if the type of contract is
                                // salary_percentage_of_income or percentage_only
                                if (showPercentage)
                                  SimpleTableRow(
                                    title: LocaleKeys.percentage_only.tr(),
                                    value:
                                        '${(latestContract?.percentage ?? 0) * 100}%',
                                    isDark: !showSalary,
                                  ),

                                // Created date
                                SimpleTableRow(
                                  title: LocaleKeys.created_at.tr(),
                                  value:
                                      '${latestContract?.createdTime.formatDateToTime()} | ${latestContract?.createdTime.formatDate()}',
                                  isDark: showPercentage && showSalary,
                                ),
                              ],
                            ),
                          ),
                          kVerticalSpace,

                          // Incentives & Deductions history
                          InfoCard(
                            title: Text(
                              LocaleKeys.incentive_or_deduction.tr(),
                              style: infoTitleStyle,
                            ),
                            // contentPadding: EdgeInsets.zero,
                            body: Column(
                              children: <Widget>[
                                ...state.incentives.map(
                                  (Incentive incentive) => CustomListTile(
                                    selectable: false,
                                    padding: const EdgeInsets.only(bottom: 14),
                                    title: Text(
                                      incentive.isIncentive
                                          ? LocaleKeys.incentive.tr()
                                          : LocaleKeys.deduction.tr(),
                                      style: infoTitleStyle,
                                    ),
                                    subTitle1: RichText(
                                      text: TextSpan(
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: Colors.black,
                                        ),
                                        children: <TextSpan>[
                                          TextSpan(
                                            text:
                                                '${LocaleKeys.the_amount.tr()}: ',
                                            style:
                                                textTheme.bodyLarge?.copyWith(
                                              color: kDarkWhiteColor400,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                '${incentive.amount.toCurrency} ${LocaleKeys.sar.tr()}',
                                            style:
                                                textTheme.bodyLarge?.copyWith(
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
                                            style:
                                                textTheme.bodyLarge?.copyWith(
                                              color: kDarkWhiteColor400,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          TextSpan(
                                            text: incentive.exchangeDate
                                                .formatDate(),
                                            style:
                                                textTheme.bodyLarge?.copyWith(
                                              color: kDarkWhiteColor500,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: GestureDetector(
                                      onTap: () => context
                                          .read<SpecialistDetailsCubit>()
                                          .removeIncentive(incentive),
                                      child: const Icon(
                                        Icons.delete_outline,
                                        color: kRedColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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
                            body: Column(
                                children: List<Widget>.generate(
                                    state.contracts.length, (int index) {
                              final Contract contract = state.contracts[
                                  state.contracts.length - index - 1];
                              final Contract? previousContract =
                                  state.contracts.getPrevious(contract);

                              return InfoCard(
                                titleBackgroundColor: kPrimaryColor50,
                                margin: EdgeInsets.fromLTRB(
                                  16,
                                  state.contracts.first == contract ? 16 : 0,
                                  16,
                                  16,
                                ),
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    // Created date & time
                                    Text(
                                      '${contract.createdTime.formatDate()} | ${contract.createdTime.formatDateToTime()}',
                                    ),

                                    // Contract type
                                    Text(
                                      contract.type?.tr() ?? '',
                                    ),
                                  ],
                                ),
                                body: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: <Widget>[
                                    // Before
                                    Expanded(
                                      flex: 2,
                                      child: previousContract == null
                                          ? Text(
                                              LocaleKeys
                                                  .no_previous_contract_changes
                                                  .tr(),
                                              style: textTheme.titleSmall,
                                              maxLines: 3,
                                            )
                                          : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Padding(
                                                  padding: contractTextPadding,
                                                  child: Text(
                                                    LocaleKeys.before_change
                                                        .tr(),
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor400,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                                if (previousContract
                                                        .isSalaryAndPercentage ||
                                                    previousContract
                                                        .isSalaryOnly)
                                                  Padding(
                                                    padding:
                                                        contractTextPadding,
                                                    child: Text(
                                                      '${previousContract.salary!.toCurrency} ${LocaleKeys.sar.tr()}',
                                                      style: textTheme
                                                          .titleSmall
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ),
                                                  ),
                                                if (previousContract
                                                        .isSalaryAndPercentage ||
                                                    previousContract
                                                        .isPercentageOnly)
                                                  Padding(
                                                    padding:
                                                        contractTextPadding,
                                                    child: Text(
                                                      '${(previousContract.percentage ?? 0) * 100}%',
                                                      style: textTheme
                                                          .titleSmall
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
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
                                        AppStrings.doubleArrowImage,
                                        height: 24,
                                        width: 24,
                                      ),
                                    ),

                                    // After
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Padding(
                                            padding: contractTextPadding,
                                            child: Text(
                                              LocaleKeys.after_change.tr(),
                                              style:
                                                  textTheme.bodyLarge?.copyWith(
                                                color: kDarkWhiteColor400,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ),
                                          if (contract.isSalaryAndPercentage ||
                                              contract.isSalaryOnly)
                                            Padding(
                                              padding: contractTextPadding,
                                              child: Text(
                                                '${contract.salary!.toCurrency} ${LocaleKeys.sar.tr()}',
                                                style: textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ),
                                          if (contract.isSalaryAndPercentage ||
                                              contract.isPercentageOnly)
                                            Padding(
                                              padding: contractTextPadding,
                                              child: Text(
                                                '${(contract.percentage ?? 0) * 100}%',
                                                style: textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            })),
                          ),
                        ],
                      ),
                    );
            },
          ),
        ),
      ),
    );
  }
}
