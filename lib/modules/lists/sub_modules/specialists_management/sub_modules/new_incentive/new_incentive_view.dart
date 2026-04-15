import 'package:auto_route/annotations.dart';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
// mirai_dropdown_menu replaced by tag-style selector
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/new_incentive/cubit/new_incentive_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:shimmer/shimmer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class NewIncentiveView extends StatefulWidget {
  final String? specialistId;

  /// Callback when the incentive is added successfully.
  /// It returns only the current user incentive.
  final Function(Incentive?)? onIncentiveAdded;

  const NewIncentiveView({this.specialistId, this.onIncentiveAdded, super.key});

  @override
  State<NewIncentiveView> createState() => _NewIncentiveViewState();
}

class _NewIncentiveViewState extends State<NewIncentiveView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final TextEditingController typeController = TextEditingController(
    text: LocaleKeys.incentive.tr(),
  );
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController valueController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final SizedBox verticalSpace = const SizedBox(height: 12);
  final FocusNode valueFocusNode = FocusNode();
  final FocusNode descriptionFocusNode = FocusNode();

  @override
  void dispose() {
    super.dispose();
    typeController.dispose();
    valueController.dispose();
    dateController.dispose();
    descriptionController.dispose();
    valueFocusNode.dispose();
    descriptionFocusNode.dispose();
  }

  Future<void> onExchangeDateTap({
    required BuildContext context,
    required String dateFormat,
    DateTime? exchangeDate,
  }) async {
    final DateTime? date = await DateTimeHelper.datePicker(
      context: context,
      title: LocaleKeys.select_exchange_date.tr(),
      initialDate: exchangeDate,
    );
    if (date != null) {
      if (context.mounted) {
        context.read<NewIncentiveCubit>().setExchangeDate(date);
      }
      dateController.text = date.formatDate(dateFormat: dateFormat);
    }
  }

  Widget _buildTypeOption({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isIncentive,
    required bool isSelected,
    required bool isLoading,
    required VoidCallback onTap,
    required TextTheme textTheme,
  }) {
    final Color optionColor = isIncentive
        ? context.appColors.primary
        : context.appColors.error;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? optionColor.withValues(alpha: 0.12)
              : context.appColors.unselectedIndicatorColor.withValues(
                  alpha: 0.05,
                ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? optionColor
                : context.appColors.unselectedIndicatorColor.withValues(
                    alpha: 0.3,
                  ),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? <BoxShadow>[
                  BoxShadow(
                    color: optionColor.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          spacing: 8,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Icon with animation
            AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 250),
              child: Icon(
                isSelected ? Icons.check_circle : icon,
                size: 32,
                color: isSelected
                    ? optionColor
                    : context.appColors.unselectedIndicatorColor,
              ),
            ),

            // Label
            Text(
              label,
              style: textTheme.titleMedium?.copyWith(
                color: isSelected
                    ? optionColor
                    : context.appColors.onSurfaceHint,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Color shimmerFillColor = context.appColors.onSurface.withValues(
      alpha: 0.04,
    );
    final TextStyle? textFiledLabelStyle = context.textTheme.labelLarge
        ?.copyWith(
          color: context.appColors.onSurfaceSecondary,
          fontWeight: FontWeight.w400,
          fontSize: 16,
        );

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.new_incentive.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<NewIncentiveCubit>(
              create: (BuildContext context) {
                final NewIncentiveCubit cubit = NewIncentiveCubit(
                  UserRepository(
                    userId: appServices.user!.id,
                    salonId: appServices.salon!.id,
                    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  ),
                  specialistId: widget.specialistId,
                );

                cubit
                    .onInit(initialSpecialistId: widget.specialistId)
                    .then(
                      (Either<String, void> value) => value.fold(
                        (String l) => CustomSnackBar.error(context, message: l),
                        (r) => null,
                      ),
                    );
                return cubit;
              },
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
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
              final String dateFormat = settings.value2;

              // Ensure dateController is initialized with today's date using the user's date format
              if (dateController.text.isEmpty) {
                dateController.text = DateTime.now().formatDate(
                  dateFormat: dateFormat,
                );
                // Also inform cubit about initial date
                if (context.read<NewIncentiveCubit>().state.exchangeDate ==
                    null) {
                  context.read<NewIncentiveCubit>().setExchangeDate(
                    DateTime.now(),
                  );
                }
              }

              final String currency =
                  settings.value3?.code ?? settings.value3?.code ?? '';

              return Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  verticalSpace,

                  Expanded(
                    child: ListView(
                      children: <Widget>[
                        // Specialist Selection Card
                        Padding(
                          padding: kScaffoldPadding,
                          child: Text.rich(
                            TextSpan(
                              text: LocaleKeys.select_specialist.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                color: context.appColors.onSurface,
                              ),
                              children: <InlineSpan>[
                                TextSpan(
                                  text: ' *',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: context.appColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // User list
                        SizedBox(
                          height: 110,
                          child: BlocBuilder<NewIncentiveCubit, NewIncentiveState>(
                            buildWhen:
                                (
                                  NewIncentiveState previous,
                                  NewIncentiveState current,
                                ) =>
                                    previous.moduleStatus.isLoading !=
                                        current.moduleStatus.isLoading ||
                                    previous.requestStatus.isLoading !=
                                        current.requestStatus.isLoading ||
                                    previous.selectedSpecialistId !=
                                        current.selectedSpecialistId ||
                                    previous.allSpecialists !=
                                        current.allSpecialists,
                            builder:
                                (
                                  BuildContext context,
                                  NewIncentiveState state,
                                ) => ListView(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                  ),
                                  children: state.moduleStatus.isLoading
                                      ? List<Widget>.generate(
                                          6,
                                          (int index) => Container(
                                            width: 100,
                                            height: 110,
                                            margin: const EdgeInsets.all(8),
                                            padding: const EdgeInsets.all(16),
                                            decoration: ShapeDecoration(
                                              shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                  width: 1,
                                                  color:
                                                      context.appColors.outline,
                                                ),
                                                borderRadius: kDefaultRadius,
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: <Widget>[
                                                // Image & country flag
                                                Shimmer.fromColors(
                                                  baseColor:
                                                      context.appColors.surface,
                                                  highlightColor: context
                                                      .appColors
                                                      .onSurface,
                                                  child: Container(
                                                    width: 40,
                                                    height: 40,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: shimmerFillColor,
                                                    ),
                                                  ),
                                                ),

                                                // Name
                                                Flexible(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 6,
                                                        ),
                                                    child: Shimmer.fromColors(
                                                      baseColor: context
                                                          .appColors
                                                          .surface,
                                                      highlightColor: context
                                                          .appColors
                                                          .onSurface,
                                                      child: Container(
                                                        width: 80,
                                                        height: 16,
                                                        decoration: BoxDecoration(
                                                          color:
                                                              shimmerFillColor,
                                                          borderRadius:
                                                              const BorderRadius.all(
                                                                Radius.circular(
                                                                  6,
                                                                ),
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ).toList()
                                      : state.allSpecialists
                                            .map(
                                              (
                                                User specialist,
                                              ) => SmallSpecialistCard(
                                                specialist: specialist,
                                                isSelected: state
                                                    .selectedSpecialistId
                                                    .contains(
                                                      specialist.id ?? '0',
                                                    ),
                                                onTap: () =>
                                                    state
                                                        .requestStatus
                                                        .isLoading
                                                    ? null
                                                    : context
                                                          .read<
                                                            NewIncentiveCubit
                                                          >()
                                                          .onSpecialistSelected(
                                                            specialist.id ??
                                                                '0',
                                                          ),
                                              ),
                                            )
                                            .toList(),
                                ),
                          ),
                        ),
                        verticalSpace,
                        verticalSpace,

                        Padding(
                          padding: kScaffoldPadding,
                          child: Form(
                            key: formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                BlocBuilder<
                                  NewIncentiveCubit,
                                  NewIncentiveState
                                >(
                                  buildWhen:
                                      (
                                        NewIncentiveState previous,
                                        NewIncentiveState current,
                                      ) =>
                                          previous.requestStatus !=
                                              current.requestStatus ||
                                          previous.isIncentive !=
                                              current.isIncentive,
                                  builder:
                                      (
                                        BuildContext context,
                                        NewIncentiveState state,
                                      ) {
                                        final bool loading =
                                            state.requestStatus.isLoading;

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            // Label
                                            Text.rich(
                                              TextSpan(
                                                text: LocaleKeys
                                                    .select_request_type
                                                    .tr(),
                                                style: textFiledLabelStyle,
                                                children: const <TextSpan>[
                                                  kMandatoryField,
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 12),

                                            // Options (enhanced tag-style selector)
                                            Row(
                                              children: <Widget>[
                                                // Incentive Option
                                                Expanded(
                                                  child: _buildTypeOption(
                                                    context: context,
                                                    label: LocaleKeys.incentive
                                                        .tr(),
                                                    icon: Icons
                                                        .add_circle_outline,
                                                    isIncentive: true,
                                                    isSelected:
                                                        state.isIncentive,
                                                    isLoading: loading,
                                                    onTap: () {
                                                      context
                                                          .read<
                                                            NewIncentiveCubit
                                                          >()
                                                          .changeIncentiveType(
                                                            true,
                                                          );
                                                      typeController.text =
                                                          LocaleKeys.incentive
                                                              .tr();
                                                    },
                                                    textTheme: textTheme,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                // Deduction Option
                                                Expanded(
                                                  child: _buildTypeOption(
                                                    context: context,
                                                    label: LocaleKeys.deduction
                                                        .tr(),
                                                    icon: Icons
                                                        .remove_circle_outline,
                                                    isIncentive: false,
                                                    isSelected:
                                                        !state.isIncentive,
                                                    isLoading: loading,
                                                    onTap: () {
                                                      context
                                                          .read<
                                                            NewIncentiveCubit
                                                          >()
                                                          .changeIncentiveType(
                                                            false,
                                                          );
                                                      typeController.text =
                                                          LocaleKeys.deduction
                                                              .tr();
                                                    },
                                                    textTheme: textTheme,
                                                  ),
                                                ),
                                              ],
                                            ),

                                            // Hidden field to keep form validation behavior
                                            Offstage(
                                              offstage: true,
                                              child: BorderlessTextField(
                                                controller: typeController,
                                                enabled: false,
                                                validator: (String? value) {
                                                  if (value.isBlank) {
                                                    return LocaleKeys
                                                        .select_request_type
                                                        .tr();
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                ),
                                verticalSpace,

                                // Value
                                BlocBuilder<
                                  NewIncentiveCubit,
                                  NewIncentiveState
                                >(
                                  buildWhen:
                                      (
                                        NewIncentiveState previous,
                                        NewIncentiveState current,
                                      ) =>
                                          previous.requestStatus !=
                                              current.requestStatus ||
                                          previous.incentiveValue !=
                                              current.incentiveValue,
                                  builder:
                                      (
                                        BuildContext context,
                                        NewIncentiveState state,
                                      ) => BorderlessTextField(
                                        controller: valueController,
                                        focusNode: valueFocusNode,
                                        enabled: !state.requestStatus.isLoading,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        inputFormatters: <TextInputFormatter>[
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        onEditingComplete: () {
                                          onExchangeDateTap(
                                            context: context,
                                            exchangeDate: state.exchangeDate,
                                            dateFormat: dateFormat,
                                          );
                                          FocusScope.of(context).unfocus();
                                        },
                                        labelWidget: Text.rich(
                                          TextSpan(
                                            style: textFiledLabelStyle,
                                            text: LocaleKeys.the_amount.tr(),
                                            children: const <TextSpan>[
                                              kMandatoryField,
                                            ],
                                          ),
                                        ),
                                        suffixWidget: MoneyText(
                                          currency: currency,
                                          value: null,
                                          currencyStyle: context
                                              .appTextStyles
                                              .button
                                              .copyWith(
                                                color: context
                                                    .appColors
                                                    .onSurfaceHint,
                                              ),
                                        ),
                                        onChanged: (String value) => context
                                            .read<NewIncentiveCubit>()
                                            .setIncentiveValue(
                                              double.tryParse(value) ?? 0,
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
                                verticalSpace,

                                // Exchange date
                                BlocBuilder<
                                  NewIncentiveCubit,
                                  NewIncentiveState
                                >(
                                  buildWhen:
                                      (
                                        NewIncentiveState previous,
                                        NewIncentiveState current,
                                      ) =>
                                          previous.requestStatus !=
                                              current.requestStatus ||
                                          previous.exchangeDate !=
                                              current.exchangeDate,
                                  builder:
                                      (
                                        BuildContext context,
                                        NewIncentiveState state,
                                      ) => BorderlessTextField(
                                        controller: dateController,
                                        enabled: false,
                                        textInputAction: TextInputAction.next,
                                        labelWidget: Text.rich(
                                          TextSpan(
                                            text: LocaleKeys.exchange_date.tr(),
                                            style: textFiledLabelStyle,
                                            children: const <TextSpan>[
                                              kMandatoryField,
                                            ],
                                          ),
                                        ),
                                        suffixWidget: Icon(
                                          Icons.calendar_today_outlined,
                                          color: context.appColors.onSurface,
                                        ),
                                        onTap: () async =>
                                            state.requestStatus.isLoading
                                            ? null
                                            : onExchangeDateTap(
                                                context: context,
                                                exchangeDate:
                                                    state.exchangeDate,
                                                dateFormat: dateFormat,
                                              ),
                                        onEditingComplete: () => FocusScope.of(
                                          context,
                                        ).requestFocus(descriptionFocusNode),
                                        validator: (String? value) {
                                          if (value.isBlank) {
                                            return LocaleKeys
                                                .select_exchange_date
                                                .tr();
                                          }
                                          return null;
                                        },
                                      ),
                                ),
                                verticalSpace,

                                // Description
                                BlocBuilder<
                                  NewIncentiveCubit,
                                  NewIncentiveState
                                >(
                                  buildWhen:
                                      (
                                        NewIncentiveState previous,
                                        NewIncentiveState current,
                                      ) =>
                                          previous.requestStatus !=
                                              current.requestStatus ||
                                          previous.description !=
                                              current.description,
                                  builder:
                                      (
                                        BuildContext context,
                                        NewIncentiveState state,
                                      ) => BorderlessTextField(
                                        controller: descriptionController,
                                        maxLength: 100,
                                        maxLines: 4,
                                        enabled: !state.requestStatus.isLoading,
                                        keyboardType: TextInputType.multiline,
                                        textInputAction: TextInputAction.done,
                                        labelWidget: Text(LocaleKeys.note.tr()),
                                        onChanged: (String value) {
                                          context
                                              .read<NewIncentiveCubit>()
                                              .setDescription(value);
                                        },
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Confirm incentive
                  SafeArea(
                    top: false,
                    minimum: kScaffoldPadding,
                    child: BlocBuilder<NewIncentiveCubit, NewIncentiveState>(
                      builder:
                          (
                            BuildContext context,
                            NewIncentiveState state,
                          ) => IndicatorButton(
                            onPressed: () {
                              if (state.requestStatus.isLoading) {
                                return;
                              }

                              // Validate form
                              bool isThereError = false;
                              if (state.selectedSpecialistId.isEmpty) {
                                context.showErrorSnackBar(
                                  message: LocaleKeys
                                      .you_have_to_select_specialist
                                      .tr(),
                                );
                                isThereError = true;
                              }
                              if (!(formKey.currentState?.validate() ?? true)) {
                                isThereError = true;
                              }
                              if (isThereError) {
                                return;
                              }

                              context.read<NewIncentiveCubit>().saveIncentive().then(
                                (
                                  Either<String, List<Incentive>> value,
                                ) => value.fold(
                                  (String l) =>
                                      context.showErrorSnackBar(message: l),
                                  (List<Incentive> incentives) async {
                                    await context.appRouter.maybePop();

                                    final Incentive? currentUserIncentive =
                                        incentives.firstWhereOrNull(
                                          (Incentive element) =>
                                              element.specialistId ==
                                              widget.specialistId,
                                        );

                                    widget.onIncentiveAdded?.call(
                                      currentUserIncentive,
                                    );

                                    if (context.mounted) {
                                      context.showSuccessSnackBar(
                                        message: state.isIncentive
                                            ? LocaleKeys
                                                  .incentive_added_successfully
                                                  .tr()
                                            : LocaleKeys
                                                  .deduction_added_successfully
                                                  .tr(),
                                      );
                                    }
                                  },
                                ),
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
      ),
    );
  }
}
