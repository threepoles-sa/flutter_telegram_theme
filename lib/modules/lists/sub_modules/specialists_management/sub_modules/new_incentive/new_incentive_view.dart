import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mirai_dropdown_menu/mirai_dropdown_menu.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/new_incentive/cubit/new_incentive_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';

@RoutePage()
class NewIncentiveView extends StatelessWidget {
  final String specialistId;

  const NewIncentiveView({
    required this.specialistId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final AppServices appServices = GetIt.I<AppServices>();
    final TextEditingController typeController =
        TextEditingController(text: LocaleKeys.incentive.tr());
    final TextEditingController valueController = TextEditingController();
    final TextEditingController dateController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    const SizedBox verticalSpace = SizedBox(height: 12);
    final FocusNode valueFocusNode = FocusNode();
    final FocusNode descriptionFocusNode = FocusNode();
    final TextStyle? textFiledLabelStyle =
        context.textTheme.labelLarge?.copyWith(
      color: kDarkWhiteColor400,
      fontWeight: FontWeight.w400,
      fontSize: 16,
    );

    final List<User> allSpecialists = <User>[
      const User(
        id: '1',
        name: 'Ahmed',
        phoneNumber: '966123456789',
        email: 'ahmed@gmail.com',
        nationality: 'EG',
      ),
      const User(
        id: '2',
        name: 'Mohammed',
        phoneNumber: '966123456789',
        nationality: 'SA',
        isActivated: false,
      ),
      const User(
        id: '3',
        name: 'Ali',
        phoneNumber: '966123456789',
        nationality: 'JA',
      ),
      const User(
        id: '4',
        name: 'Khalid',
        phoneNumber: '966123456789',
      ),
      const User(
        id: '5',
        name: 'Abdullah',
        phoneNumber: '966123456789',
      ),
      const User(
        id: '6',
        name: 'Nasser',
        phoneNumber: '966123456789',
      ),
    ];

    // Resort [allSpecialists] list by put [specialistId] at the first index
    allSpecialists.sort((User a, User b) {
      if (a.id == specialistId) {
        return -1;
      } else if (b.id == specialistId) {
        return 1;
      } else {
        return 0;
      }
    });

    Future<void> onExchangeDateTap({
      required BuildContext context,
      DateTime? exchangeDate,
    }) async {
      final DateTime? date = await DateTimeHelper.datePicker(
        context: context,
        title: LocaleKeys.select_exchange_date.tr(),
        initialDate: exchangeDate,
      );
      if (date != null) {
        context.read<NewIncentiveCubit>().setExchangeDate(date);
        dateController.text = date.formatDate();
      }
    }

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.new_incentive.tr()),
        ),
        body: BlocProvider<NewIncentiveCubit>(
          create: (BuildContext context) => NewIncentiveCubit(
            UserRepository(
              userId: appServices.user!.id,
              salonId: appServices.salon!.id,
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            ),
            specialistId: specialistId,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              verticalSpace,

              Expanded(
                child: ListView(
                  children: <Widget>[
                    // User title
                    Padding(
                      padding: kScaffoldPadding,
                      child: RichText(
                        text: TextSpan(
                          text: LocaleKeys.select_specialist.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            color: kBlackColor,
                          ),
                          children: <InlineSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.titleMedium?.copyWith(
                                color: kRedColor,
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
                        buildWhen: (
                          NewIncentiveState previous,
                          NewIncentiveState current,
                        ) =>
                            previous.selectedSpecialistId !=
                            current.selectedSpecialistId,
                        builder: (
                          BuildContext context,
                          NewIncentiveState state,
                        ) =>
                            ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                          ),
                          children: <Widget>[
                            for (User specialist in allSpecialists)
                              SmallSpecialistCard(
                                specialist: specialist,
                                isSelected: state.selectedSpecialistId.contains(
                                  specialist.id ?? '0',
                                ),
                                onTap: () => context
                                    .read<NewIncentiveCubit>()
                                    .onSpecialistSelected(
                                      specialist.id ?? '0',
                                    ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    verticalSpace,
                    verticalSpace,

                    Padding(
                      padding: kScaffoldPadding,
                      child: Column(
                        children: <Widget>[
                          BlocBuilder<NewIncentiveCubit, NewIncentiveState>(
                            buildWhen: (
                              NewIncentiveState previous,
                              NewIncentiveState current,
                            ) =>
                                previous.isIncentive != current.isIncentive,
                            builder: (
                              BuildContext context,
                              NewIncentiveState state,
                            ) =>
                                MiraiDropDownMenu<String>(
                              key: UniqueKey(),
                              itemBackgroundColor: kWhiteColor,
                              selectedItemBackgroundColor: kWhiteColor,
                              animationDuration: kThemeAnimationDuration,
                              mode: MiraiPopupMenuMode.dropDownMenu,
                              showSelectedItemBackgroundColor: false,
                              listThumbVisibility: false,
                              valueNotifier: ValueNotifier<String>(
                                state.isIncentive
                                    ? LocaleKeys.incentive.tr()
                                    : LocaleKeys.deduction.tr(),
                              ),
                              children: <String>[
                                LocaleKeys.incentive.tr(),
                                LocaleKeys.deduction.tr(),
                              ],
                              itemWidgetBuilder: (
                                int index,
                                String? item, {
                                bool isItemSelected = false,
                              }) =>
                                  Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item ?? '',
                                    style: textTheme.titleMedium!.copyWith(
                                      color: isItemSelected
                                          ? kPrimaryColor
                                          : kDarkWhiteColor500,
                                    ),
                                  ),
                                ],
                              ),
                              onChanged: (String? value) {
                                context
                                    .read<NewIncentiveCubit>()
                                    .changeIncentiveType(
                                      value == LocaleKeys.incentive.tr(),
                                    );
                                typeController.text = value ?? '';

                                // Focus next field
                                FocusScope.of(context)
                                    .requestFocus(valueFocusNode);
                              },
                              child: BorderlessTextField(
                                key: GlobalKey(),
                                controller: typeController,
                                enabled: false,
                                suffixWidget: const Icon(
                                  Icons.expand_more_outlined,
                                  color: kDarkWhiteColor500,
                                ),
                              ),
                            ),
                          ),
                          verticalSpace,

                          // Value
                          BlocBuilder<NewIncentiveCubit, NewIncentiveState>(
                            buildWhen: (
                              NewIncentiveState previous,
                              NewIncentiveState current,
                            ) =>
                                previous.incentiveValue !=
                                current.incentiveValue,
                            builder: (
                              BuildContext context,
                              NewIncentiveState state,
                            ) =>
                                BorderlessTextField(
                              controller: valueController,
                              focusNode: valueFocusNode,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onEditingComplete: () {
                                onExchangeDateTap(
                                  context: context,
                                  exchangeDate: state.exchangeDate,
                                );
                                FocusScope.of(context).unfocus();
                              },
                              labelWidget: RichText(
                                text: TextSpan(
                                  style: textFiledLabelStyle,
                                  text: LocaleKeys.cost.tr(),
                                  children: const <TextSpan>[kMandatoryField],
                                ),
                              ),
                              suffixWidget: Text(
                                LocaleKeys.sar.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  color: kDarkWhiteColor400,
                                ),
                              ),
                              onChanged: (String value) {
                                context
                                    .read<NewIncentiveCubit>()
                                    .setIncentiveValue(
                                      double.parse(value),
                                    );
                              },
                            ),
                          ),
                          verticalSpace,

                          // Exchange date
                          BlocBuilder<NewIncentiveCubit, NewIncentiveState>(
                            buildWhen: (
                              NewIncentiveState previous,
                              NewIncentiveState current,
                            ) =>
                                previous.exchangeDate != current.exchangeDate,
                            builder: (
                              BuildContext context,
                              NewIncentiveState state,
                            ) =>
                                BorderlessTextField(
                              controller: dateController,
                              enabled: false,
                              textInputAction: TextInputAction.next,
                              labelWidget: RichText(
                                text: TextSpan(
                                  text: LocaleKeys.exchange_date.tr(),
                                  style: textFiledLabelStyle,
                                  children: const <TextSpan>[kMandatoryField],
                                ),
                              ),
                              suffixWidget: const Icon(
                                Icons.calendar_today_outlined,
                                color: kBlackColor,
                              ),
                              onTap: () async => onExchangeDateTap(
                                context: context,
                                exchangeDate: state.exchangeDate,
                              ),
                              onEditingComplete: () => FocusScope.of(context)
                                  .requestFocus(descriptionFocusNode),
                            ),
                          ),
                          verticalSpace,

                          // Description
                          BlocBuilder<NewIncentiveCubit, NewIncentiveState>(
                            buildWhen: (
                              NewIncentiveState previous,
                              NewIncentiveState current,
                            ) =>
                                previous.description != current.description,
                            builder: (
                              BuildContext context,
                              NewIncentiveState state,
                            ) =>
                                BorderlessTextField(
                              controller: descriptionController,
                              maxLines: 4,
                              keyboardType: TextInputType.multiline,
                              labelWidget: Text(
                                LocaleKeys.note.tr(),
                              ),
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
                  ],
                ),
              ),

              // Confirm incentive
              Padding(
                padding: kScaffoldPadding,
                child: BlocBuilder<NewIncentiveCubit, NewIncentiveState>(
                  builder: (BuildContext context, NewIncentiveState state) =>
                      IndicatorButton(
                    onPressed: () {
                      // Validate form
                      if (typeController.text.isEmpty ||
                          valueController.text.isEmpty ||
                          dateController.text.isEmpty) {
                        context.showErrorSnackBar(
                          message: LocaleKeys.please_fill_out_the_form.tr(),
                        );
                        return;
                      }
                    },
                    isLoading: state.requestStatus.isLoading,
                    text: LocaleKeys.confirm_adding.tr(),
                    onLoadingText: LocaleKeys.confirming.tr(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
