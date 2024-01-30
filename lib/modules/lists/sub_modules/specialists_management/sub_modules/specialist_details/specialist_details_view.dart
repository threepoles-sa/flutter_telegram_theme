import 'package:auto_route/annotations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/double_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/cubit/specialist_details_cubit.dart';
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

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.specialist_details.tr()),
        ),
        body: BlocProvider<SpecialistDetailsCubit>(
          create: (BuildContext context) => SpecialistDetailsCubit(),
          child: BlocBuilder<SpecialistDetailsCubit, SpecialistDetailsState>(
            buildWhen: (
              SpecialistDetailsState previous,
              SpecialistDetailsState current,
            ) =>
                previous.moduleStatus != current.moduleStatus,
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
                            // Specialist info
                            InfoCard(
                              title: Text(
                                LocaleKeys.specialist_data.tr(),
                                style: infoTitleStyle,
                              ),
                              contentPadding: EdgeInsets.zero,
                              body: CustomListTile(
                                selectable: false,
                                borderColor: kTransparent,
                                image: specialist.imgUrl.isBlank
                                    ? kPersonPlaceholder.image
                                    : CachedNetworkImageProvider(
                                        specialist.imgUrl ?? '',
                                      ),
                                title: Text(
                                  specialist.name,
                                  style: textTheme.titleLarge,
                                ),
                                subTitle1: Row(
                                  children: <Widget>[
                                    Text(
                                      specialist
                                              .phoneNumber?.formatPhoneNumber ??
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
                                        text:
                                            '${LocaleKeys.nationality.tr()}: ',
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kDarkWhiteColor400,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      TextSpan(
                                        text: specialist.nationality,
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
                                            '${specialist.aveTime} ${LocaleKeys.minute_symbol.tr()}',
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
                              contentPadding: EdgeInsets.zero,
                              body: Column(
                                children: [
                                  // Contract type
                                  SimpleTableRow(
                                    title: LocaleKeys.contract_type.tr(),
                                    value: state.contract?.type?.tr() ??
                                        LocaleKeys.not_exist.tr(),
                                  ),

                                  // Salary. Shows if the type of contract is
                                  // salary_percentage_of_income or salary_only
                                  if ((state.contract?.isSalaryOnly ?? false) ||
                                      (state.contract?.isSalaryAndPercentage ??
                                          false))
                                    SimpleTableRow(
                                      title: LocaleKeys.salary.tr(),
                                      value:
                                          state.contract?.salary?.toCurrency ??
                                              LocaleKeys.not_exist.tr(),
                                      isDark: true,
                                    ),

                                  // Percentage. Shows if the type of contract is
                                  // salary_percentage_of_income or percentage_only
                                  if ((state.contract?.isSalaryOnly ?? false) ||
                                      (state.contract?.isSalaryAndPercentage ??
                                          false))
                                    SimpleTableRow(
                                      title: LocaleKeys.salary.tr(),
                                      value:
                                          '${state.contract?.percentage ?? 0}%',
                                    ),

                                  // Created date
                                  SimpleTableRow(
                                    title: LocaleKeys.created_at.tr(),
                                    value:
                                        '${state.contract!.createdTime.formatTime(languageCode: languageCode)} | ${state.contract!.createdTime.formatDate()}',
                                  ),
                                ],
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
