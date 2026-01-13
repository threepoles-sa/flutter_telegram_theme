import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_option_card.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';

class SalonTypeScreen extends StatelessWidget {
  const SalonTypeScreen({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OnboardingCubit, OnboardingState>(
    builder: (BuildContext context, OnboardingState state) {
      const String sectionKey = 'salon_type';
      final List<int> selectedIds = state.getSelectedOptionIds(sectionKey);
      final int? selectedAnswerId = selectedIds.firstOrNull;

      final String title =
          state.content?.salonType.getTitle(context.locale.languageCode) ??
          'What type of salon do you manage?';

      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            StaggeredAnimationItem(
              delay: const Duration(milliseconds: 700),
              slideDuration: const Duration(milliseconds: 300),
              child: Center(
                child: Text(
                  title,
                  style: OnboardingStyles.titleStyle(context),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 24),

            Expanded(
              child: ListView(
                children: <Widget>[
                  ...List<Widget>.generate(
                    state.content?.salonType.options?.length ?? 0,
                    (int index) {
                      final OnboardingOptionModel option =
                          state.content!.salonType.options![index];
                      final int? answerId = option.answerId;
                      final bool isSelected = answerId != null &&
                          selectedAnswerId == answerId;

                      final String optionText = option.getText(
                        context.locale.languageCode,
                      );
                      final String? optionDescription = option.getDescription(
                        context.locale.languageCode,
                      );
                      final IconData iconData = option.icon ?? Icons.store;

                      return StaggeredAnimationItem(
                        delay: Duration(milliseconds: 600 - (index * 100)),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OnboardingOptionCard(
                            title: optionText,
                            subtitle: optionDescription,
                            icon: iconData,
                            selected: isSelected,
                            onTap: () {
                              if (answerId != null) {
                                context.read<OnboardingCubit>().selectSingleOption(
                                  sectionKey: sectionKey,
                                  answerId: answerId,
                                );
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  if (selectedAnswerId != null)
                    StaggeredAnimationItem(
                      key: ValueKey(selectedAnswerId),
                      delay: const Duration(milliseconds: 700),
                      child: Builder(
                        builder: (BuildContext context) {
                          final OnboardingOptionModel? selectedOption = state
                              .content
                              ?.salonType
                              .options
                              ?.firstWhere(
                                (OnboardingOptionModel o) =>
                                    o.answerId == selectedAnswerId,
                                orElse: () => const OnboardingOptionModel(
                                  id: '',
                                  text: <String, String>{},
                                ),
                              );
                          if (selectedOption == null ||
                              !selectedOption.showField) {
                            return const SizedBox.shrink();
                          }
                          final String? fieldTitle = selectedOption
                              .getFieldTitle(context.locale.languageCode);
                          final String? label = selectedOption.getFieldHint(
                            context.locale.languageCode,
                          );
                          return Padding(
                            padding: const EdgeInsets.only(top: 0, bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (fieldTitle != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text(
                                      fieldTitle,
                                      style: OnboardingStyles.bodyStyle(context)
                                          .copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: OnboardingStyles.primaryText,
                                          ),
                                    ),
                                  ),
                                TextField(
                                  onChanged: (String v) => context
                                      .read<OnboardingCubit>()
                                      .updateTextInput(
                                        sectionKey: sectionKey,
                                        answerId: selectedAnswerId,
                                        textInput: v,
                                      ),
                                  style: const TextStyle(
                                    color: OnboardingStyles.primaryText,
                                  ),
                                  decoration:
                                      OnboardingStyles.textFieldDecoration(
                                        label:
                                            label ?? LocaleKeys.optional.tr(),
                                      ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 150),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
