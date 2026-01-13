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

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OnboardingCubit, OnboardingState>(
    builder: (BuildContext context, OnboardingState state) {
      const String sectionKey = 'support_assignment';
      final List<int> selectedIds = state.getSelectedOptionIds(sectionKey);
      final int? selectedAnswerId = selectedIds.firstOrNull;

      final String title =
          state.content?.supportAssignment.getTitle(
            context.locale.languageCode,
          ) ??
          'Would you like to schedule a support call?';
      final String subtitle =
          state.content?.supportAssignment.getSubtitle(
            context.locale.languageCode,
          ) ??
          'Our team is ready to help you get started';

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
            const SizedBox(height: 12),
            StaggeredAnimationItem(
              delay: const Duration(milliseconds: 700),
              child: Center(
                child: Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: ListView(
                children: <Widget>[
                  ...?state.content?.supportAssignment.options
                      ?.asMap()
                      .entries
                      .map((MapEntry<int, OnboardingOptionModel> entry) {
                        final int index = entry.key;
                        final OnboardingOptionModel option = entry.value;
                        final int? answerId = option.answerId;
                        final bool isSelected = answerId != null &&
                            selectedAnswerId == answerId;
                        final String optionText = option.getText(
                          context.locale.languageCode,
                        );
                        final String? optionDescription = option.getDescription(
                          context.locale.languageCode,
                        );
                        final IconData iconData =
                            option.icon ?? Icons.support_agent;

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
                      }),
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
