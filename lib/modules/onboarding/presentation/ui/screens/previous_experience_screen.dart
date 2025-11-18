import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
// import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_option_card.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';

class PreviousExperienceScreen extends StatelessWidget {
  const PreviousExperienceScreen({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OnboardingCubit, OnboardingState>(
    builder: (BuildContext context, OnboardingState state) {
      final String screenId = 'previous_experience';
      final String? selectedOptionId =
          state.answers[screenId]?.selectedOptionIds.firstOrNull;

      final String title =
          state.content?.previousExperience.getTitle(
            context.locale.languageCode,
          ) ??
          'Do you have previous experience?';

      return GestureDetector(
        onTap: () {
          // Dismiss keyboard when tapping outside
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              kGap60,
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 100),
                duration: const Duration(milliseconds: 300),
                child: Text(
                  title,
                  style: OnboardingStyles.titleStyle(context),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: <Widget>[
                    ...List<Widget>.generate(
                      state.content?.previousExperience.options?.length ?? 0,
                      (int index) {
                        final OnboardingOptionModel option =
                            state.content!.previousExperience.options![index];
                        final String optionId = option.id;
                        final bool isSelected = selectedOptionId == optionId;
                        final String optionText = option.getText(
                          context.locale.languageCode,
                        );
                        final String? optionDescription = option.getDescription(
                          context.locale.languageCode,
                        );
                        final IconData icon = option.icon ?? Icons.help_outline;

                        return StaggeredAnimationItem(
                          delay: Duration(milliseconds: 300 + (index * 100)),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: OnboardingOptionCard(
                              title: optionText,
                              subtitle: optionDescription,
                              icon: icon,
                              selected: isSelected,
                              onTap: () {
                                context.read<OnboardingCubit>().saveAnswer(
                                  screenId: screenId,
                                  selectedOptionIds: <String>[optionId],
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    if (selectedOptionId != null)
                      Builder(
                        builder: (BuildContext context) {
                          final OnboardingOptionModel? selectedOption = state
                              .content
                              ?.previousExperience
                              .options
                              ?.firstWhere(
                                (OnboardingOptionModel o) =>
                                    o.id == selectedOptionId,
                                orElse: () => const OnboardingOptionModel(
                                  id: '',
                                  text: <String, String>{},
                                ),
                              );
                          if (selectedOption == null ||
                              !selectedOption.showField) {
                            return const SizedBox.shrink();
                          }
                          final String? label = selectedOption.getFieldHint(
                            context.locale.languageCode,
                          );
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextField(
                              autofocus: false,
                              onChanged: (String v) => context
                                  .read<OnboardingCubit>()
                                  .updateTextInput(
                                    screenId: screenId,
                                    textInput: v,
                                  ),
                              style: const TextStyle(
                                color: OnboardingStyles.primaryText,
                              ),
                              decoration: OnboardingStyles.textFieldDecoration(
                                label: label ?? LocaleKeys.optional.tr(),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
