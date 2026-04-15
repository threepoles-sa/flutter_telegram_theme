import 'package:auto_route/annotations.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/new_contract/cubit/new_contract_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/num_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/widgets/role_chips.dart';

@RoutePage()
class NewContractView extends StatefulWidget {
  final String specialistId;
  final Contract? latestContract;
  final User? user;
  final bool isEditing;
  final void Function(Contract)? onContractAdded;

  const NewContractView({
    required this.specialistId,
    this.latestContract,
    this.user,
    super.key,
    this.onContractAdded,
  }) : isEditing = latestContract == null;

  @override
  State<NewContractView> createState() => _NewContractViewState();
}

class _NewContractViewState extends State<NewContractView> {
  late final TextEditingController salaryController;
  late final TextEditingController percentageController;
  final AppServices appServices = GetIt.I<AppServices>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final List<TextInputFormatter> _inputFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
  ];

  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  @override
  void initState() {
    super.initState();
    salaryController = TextEditingController(
      text:
          widget.latestContract?.salary == null ||
              (widget.latestContract?.salary ?? 0) < 1
          ? null
          : widget.latestContract!.salary.toString(),
    );
    percentageController = TextEditingController(
      text:
          widget.latestContract?.percentage == null ||
              (widget.latestContract?.percentage ?? 0) <= 0
          ? null
          : (widget.latestContract!.percentage.decimalMultiply(100)).toString(),
    );
  }

  @override
  void dispose() {
    super.dispose();
    salaryController.dispose();
    percentageController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          leading: NavigationHelper.buildBackButton(context),
          title: Text(
            widget.isEditing
                ? LocaleKeys.edit_contract.tr()
                : LocaleKeys.add_contract.tr(),
          ),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<NewContractCubit>(
              create: (BuildContext context) => NewContractCubit(
                UserRepository(
                  userId: appServices.user?.id,
                  salonId: appServices.salon?.id,
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                ),
                currentContract: widget.latestContract,
              ),
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child: Padding(
            padding: kScaffoldPadding,
            child: BlocBuilder<NewContractCubit, NewContractState>(
              builder: (BuildContext context, NewContractState state) {
                final bool isEditingEnabled = !state.requestStatus.isLoading;
                final Size size = WebMaxSize.of(context);
                final double width = size.width;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: ListView(
                        children: <Widget>[
                          // Selected specialist card
                          if (widget.user != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 12.0,
                                bottom: 16,
                              ),
                              child: CustomListTile(
                                leadingHeight: 80,
                                selectable: false,
                                margin: EdgeInsets.zero,
                                image:
                                    (widget.user?.imgUrl?.trim().isEmpty ??
                                        true)
                                    ? kPersonPlaceholder.image
                                    : CachedNetworkImageProvider(
                                        widget.user!.imgUrl!,
                                      ),
                                title: Text(
                                  widget.user!.name,
                                  style: context.textTheme.titleMedium,
                                ),
                                subTitle1: RoleChips(roles: widget.user!.roles),
                                onPress: () => widget.user != null
                                    ? context.appRouter.push(
                                        SpecialistDetailsRoute(
                                          specialist: widget.user!,
                                        ),
                                      )
                                    : null,
                              ),
                            ),

                          // Contract type title
                          Text(
                            LocaleKeys.contract_type.tr(),
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          // Toggle buttons
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: ToggleButtons(
                                color: kRed100,
                                constraints: BoxConstraints(
                                  maxWidth: (width / 3) - 14,
                                ), // Remove minWidth constraint
                                isSelected: <bool>[
                                  state.contractType.isSalaryOnly,
                                  state.contractType.isPercentageOnly,
                                  state.contractType.isSalaryPercentageOfIncome,
                                ],
                                onPressed: (int index) {
                                  if (!isEditingEnabled) {
                                    return;
                                  }
                                  String contractType = '';
                                  switch (index) {
                                    case 0:
                                      contractType = 'salary_only';
                                      break;
                                    case 1:
                                      contractType = 'percentage_only';
                                      break;
                                    case 2:
                                      contractType =
                                          'salary_percentage_of_income';
                                      break;
                                  }
                                  _eventSender?.addEvent(
                                    AnalyticsEvent(
                                      _eventTags.formFieldChanged,
                                      properties: <String, dynamic>{
                                        'item_name': 'contract_type',
                                        'value': contractType,
                                      },
                                    ),
                                  );
                                  switch (index) {
                                    case 0:
                                      context
                                          .read<NewContractCubit>()
                                          .setContractType(
                                            ContractType.salary_only,
                                          );
                                      break;
                                    case 1:
                                      context
                                          .read<NewContractCubit>()
                                          .setContractType(
                                            ContractType.percentage_only,
                                          );
                                      break;
                                    case 2:
                                      context
                                          .read<NewContractCubit>()
                                          .setContractType(
                                            ContractType
                                                .salary_percentage_of_income,
                                          );
                                      break;
                                    default:
                                      break;
                                  }
                                },
                                children: <Widget>[
                                  ToggleOption(
                                    title: LocaleKeys.salary_only.tr(),
                                    isSelected: state.contractType.isSalaryOnly,
                                    minWidth: width / 3,
                                  ),
                                  ToggleOption(
                                    title: LocaleKeys.percentage_of_income_only
                                        .tr(),
                                    isSelected:
                                        state.contractType.isPercentageOnly,
                                    minWidth: width / 3,
                                  ),
                                  ToggleOption(
                                    title: LocaleKeys
                                        .salary_percentage_of_income
                                        .tr(),
                                    isSelected: state
                                        .contractType
                                        .isSalaryPercentageOfIncome,
                                    minWidth: width / 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Form(
                            key: formKey,
                            child: Row(
                              children: <Widget>[
                                // Salary input
                                if (state.contractType.isSalaryOnly ||
                                    state
                                        .contractType
                                        .isSalaryPercentageOfIncome) ...<
                                  Widget
                                >[
                                  Expanded(
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: BorderlessTextField(
                                        controller: salaryController,
                                        enabled: isEditingEnabled,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        inputFormatters: _inputFormatters,
                                        textAlign: TextAlign.start,
                                        autofocus: false,
                                        suffixWidget:
                                            salaryController.text.isEmpty
                                            ? null
                                            : GestureDetector(
                                                onTap: () {
                                                  if (isEditingEnabled) {
                                                    context
                                                        .read<
                                                          NewContractCubit
                                                        >()
                                                        .setSalary(0);
                                                    salaryController.clear();
                                                  }
                                                },
                                                child: const Icon(
                                                  Icons.close,
                                                  color: kDarkWhiteColor500,
                                                ),
                                              ),
                                        labelWidget: Text.rich(
                                          TextSpan(
                                            text: LocaleKeys.salary.tr(),
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                  color: kBlackColor900,
                                                ),
                                            children: const <InlineSpan>[
                                              kMandatoryField,
                                            ],
                                          ),
                                        ),
                                        prefixWidget:
                                            BlocSelector<
                                              UserSettingsCubit,
                                              UserSettingsState,
                                              Currency?
                                            >(
                                              selector:
                                                  (UserSettingsState state) =>
                                                      state
                                                          .salonSettings
                                                          ?.currency,
                                              builder:
                                                  (
                                                    BuildContext context,
                                                    Currency? currency,
                                                  ) => Padding(
                                                    padding:
                                                        const EdgeInsetsDirectional.only(
                                                          end: 8.0,
                                                        ),
                                                    child: MoneyText(
                                                      currency:
                                                          currency?.code ?? '',
                                                      value: null,
                                                      currencyStyle: context
                                                          .appTextStyles
                                                          .button
                                                          .copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                    ),
                                                  ),
                                            ),
                                        onChanged: (String? value) => context
                                            .read<NewContractCubit>()
                                            .setSalary(
                                              double.tryParse(value ?? '') ?? 0,
                                            ),
                                        validator: (String? value) =>
                                            value.isBlank
                                            ? LocaleKeys.enter_the_amount.tr()
                                            : (double.tryParse(value ?? '') ??
                                                      0) <
                                                  1
                                            ? LocaleKeys
                                                  .add_value_greater_than_zero
                                                  .tr()
                                            : null,
                                      ),
                                    ),
                                  ),
                                  if (state
                                      .contractType
                                      .isSalaryPercentageOfIncome)
                                    kHorizontalSpace,
                                ],

                                // Percentage input
                                if (state.contractType.isPercentageOnly ||
                                    state
                                        .contractType
                                        .isSalaryPercentageOfIncome)
                                  Expanded(
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: BorderlessTextField(
                                        controller: percentageController,
                                        enabled: isEditingEnabled,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        inputFormatters: _inputFormatters,
                                        textAlign: TextAlign.start,
                                        textDirection: TextDirection.ltr,
                                        maxLength: 7,
                                        autofocus: false,
                                        suffixWidget:
                                            percentageController.text.isEmpty
                                            ? null
                                            : GestureDetector(
                                                onTap: () {
                                                  if (isEditingEnabled) {
                                                    context
                                                        .read<
                                                          NewContractCubit
                                                        >()
                                                        .setPercentage(0);
                                                    percentageController
                                                        .clear();
                                                  }
                                                },
                                                child: const Icon(
                                                  Icons.close,
                                                  color: kDarkWhiteColor500,
                                                ),
                                              ),
                                        labelWidget: Text.rich(
                                          TextSpan(
                                            text: LocaleKeys.percentage_only
                                                .tr(),
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                  color: kBlackColor900,
                                                ),
                                            children: const <InlineSpan>[
                                              kMandatoryField,
                                            ],
                                          ),
                                        ),
                                        onChanged: (String? value) => context
                                            .read<NewContractCubit>()
                                            .setPercentage(
                                              (double.tryParse(value ?? '') ??
                                                      0) /
                                                  100,
                                            ),
                                        prefixWidget: Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                                end: 8.0,
                                              ),
                                          child: Text(
                                            '%',
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                  color: kBlackColor900,
                                                ),
                                          ),
                                        ),
                                        validator: (String? value) {
                                          if (value.isBlank) {
                                            return LocaleKeys.enter_the_amount
                                                .tr();
                                          }
                                          final double percentage =
                                              double.tryParse(value ?? '') ?? 0;
                                          if (percentage < 1) {
                                            return LocaleKeys
                                                .add_value_greater_than_zero
                                                .tr();
                                          }
                                          if (percentage > 100) {
                                            return LocaleKeys
                                                .add_value_less_than_or_equal_100
                                                .tr();
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Hint text
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(top: 40),
                            decoration: BoxDecoration(
                              borderRadius: kDefaultRadius,
                              color: kBlueColor.withValues(alpha: 0.1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 30,
                                  color: kBlueColor,
                                ),
                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 8,
                                    ),
                                    child: Text(
                                      LocaleKeys.update_contract_hint.tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kBlueColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Confirm button
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: IndicatorButton(
                          onPressed: () async {
                            PremiumHelper.wrapMethodWithPremium(
                              context: context,
                              () async {
                                _eventSender?.addEvent(
                                  AnalyticsEvent(
                                    _eventTags.formSubmitted,
                                    properties: <String, dynamic>{
                                      'item_name': 'new_contract',
                                      'is_editing': widget.isEditing,
                                      'specialist_id': widget.specialistId,
                                    },
                                  ),
                                );
                                if (formKey.currentState?.validate() != true ||
                                    state.requestStatus.isLoading) {
                                  _eventSender?.addEvent(
                                    AnalyticsEvent(
                                      _eventTags.formFieldInvalid,
                                      properties: <String, dynamic>{
                                        'item_name': 'new_contract',
                                        'result': 'validation_failed',
                                        'reason': 'invalid_fields',
                                        'specialist_id': widget.specialistId,
                                      },
                                    ),
                                  );
                                  return;
                                }
                                await context
                                    .read<NewContractCubit>()
                                    .confirm(specialistId: widget.specialistId)
                                    .then((Either<String, Contract> value) {
                                      value.fold(
                                        (String l) {
                                          context.showErrorSnackBar(message: l);
                                          _eventSender?.addEvent(
                                            AnalyticsEvent(
                                              _eventTags.formSubmissionFailed,
                                              properties: <String, dynamic>{
                                                'item_name': 'new_contract',
                                                'result': 'create_failed',
                                                'reason': l,
                                                'specialist_id':
                                                    widget.specialistId,
                                              },
                                            ),
                                          );
                                        },
                                        (Contract r) async {
                                          widget.onContractAdded?.call(r);
                                          await context.appRouter.maybePop();
                                          _eventSender?.addEvent(
                                            AnalyticsEvent(
                                              _eventTags.formSubmissionSuccess,
                                              properties: <String, dynamic>{
                                                'item_name': 'new_contract',
                                                'result': 'create_success',
                                                'specialist_id':
                                                    widget.specialistId,
                                              },
                                            ),
                                          );
                                        },
                                      );
                                    });
                              },
                            );
                          },
                          isLoading: state.requestStatus.isLoading,
                          text: LocaleKeys.confirm_adding.tr(),
                          onLoadingText: LocaleKeys.confirming.tr(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ).webMax(),
      ),
    );
  }
}
