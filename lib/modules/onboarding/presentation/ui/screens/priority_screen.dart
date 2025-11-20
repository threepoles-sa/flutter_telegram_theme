import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_option_card.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';

class PriorityScreen extends StatelessWidget {
  const PriorityScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (BuildContext context, OnboardingState state) {
          final String screenId = 'priority';
          final String? selectedOptionId =
              state.answers[screenId]?.selectedOptionIds.firstOrNull;

          final String title =
              state.content?.priority.getTitle(context.locale.languageCode) ??
              'What\'s your top priority?';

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
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 150),
                    itemCount: state.content?.priority.options?.length ?? 0,
                    itemBuilder: (BuildContext context, int index) {
                      final OnboardingOptionModel option =
                          state.content!.priority.options![index];
                      final String optionId = option.id;
                      final bool isSelected = selectedOptionId == optionId;

                      final String optionText = option.getText(
                        context.locale.languageCode,
                      );
                      final String? optionDesc = option.getDescription(
                        context.locale.languageCode,
                      );

                      final IconData iconData = option.icon ?? Icons.flag;

                      return StaggeredAnimationItem(
                        delay: Duration(milliseconds: 600 - (index * 100)),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OnboardingOptionCard(
                            title: optionText,
                            subtitle: optionDesc,
                            icon: iconData,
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
                ),
              ],
            ),
          );
        },
      );
}
