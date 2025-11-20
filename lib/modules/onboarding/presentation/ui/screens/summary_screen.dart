import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (BuildContext context, OnboardingState state) {
          final String title =
              state.content?.summary.getTitle(context.locale.languageCode) ??
              'Your expectations are our priority';
          final String subtitle =
              state.content?.summary.getSubtitle(context.locale.languageCode) ??
              'Let\'s start turning them into profits';
          final String? description = state.content?.summary.getDescription(
            context.locale.languageCode,
          );

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: <Widget>[
                StaggeredAnimationItem(
                  delay: const Duration(milliseconds: 700),
                  slideDuration: const Duration(milliseconds: 300),
                  child: Center(
                    child: Text(
                      title,
                      style: OnboardingStyles.headlineStyle(
                        context,
                      ).copyWith(color: Colors.white60),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const StaggeredAnimationItem(
                          delay: Duration(milliseconds: 500),
                          child: Icon(
                            Icons.check_circle_outline,
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        StaggeredAnimationItem(
                          delay: const Duration(milliseconds: 300),
                          child: Text(
                            subtitle,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (description != null) ...<Widget>[
                          const SizedBox(height: 12),
                          StaggeredAnimationItem(
                            delay: const Duration(milliseconds: 100),
                            child: Text(
                              description,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 150),
              ],
            ),
          );
        },
      );
}
