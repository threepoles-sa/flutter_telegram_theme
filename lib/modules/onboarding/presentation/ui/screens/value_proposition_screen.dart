import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';

class ValuePropositionScreen extends StatelessWidget {
  const ValuePropositionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (BuildContext context, OnboardingState state) {
        final String title =
            state.content?.valueProp.getTitle(context.locale.languageCode) ??
            LocaleKeys.welcome.tr();
        final String subtitle =
            state.content?.valueProp.getSubtitle(context.locale.languageCode) ??
            'Design your business to earn more';
        final String? description = state.content?.valueProp.getDescription(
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
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Colors.white60,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const StaggeredAnimationItem(
                        delay: Duration(milliseconds: 500),
                        child: Icon(
                          Icons.business_center,
                          size: 80,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 24),
                      StaggeredAnimationItem(
                        delay: const Duration(milliseconds: 300),
                        child: Text(
                          subtitle,
                          style: textTheme.headlineSmall?.copyWith(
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
                            style: textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                            ),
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
}
