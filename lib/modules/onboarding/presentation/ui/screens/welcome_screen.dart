import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/core/services/onboarding_storage_helper.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/language_selector_widget.dart';
import 'package:skeletonizer/skeletonizer.dart';

class WelcomeScreen extends StatefulWidget {
  final Function(Rect, double)? onRegisterTap;

  const WelcomeScreen({super.key, this.onRegisterTap});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late OnboardingCubit _cubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit = context.read<OnboardingCubit>();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final bool isArabic = context.locale.languageCode == 'ar';
    const double cardRadius = 16.0;

    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (BuildContext context, OnboardingState state) {
        final String title =
            state.content?.welcome.getTitle(context.locale.languageCode) ??
            LocaleKeys.welcome.tr();
        final String subtitle =
            state.content?.welcome.getSubtitle(context.locale.languageCode) ??
            'Smart Salon Management';

        return Stack(
          children: <Widget>[
            Padding(
              padding: kScaffoldPadding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const Spacer(),

                  Image.asset(AppStrings.appLogo, width: 150),
                  const SizedBox(height: 40),

                  Text(
                    title,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, bottom: 40),
                    child: Text(
                      subtitle,
                      style: textTheme.bodyLarge?.copyWith(
                        color: kDarkWhiteColor500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Register card (primary) - styled to match app's background theme
                  Skeleton.leaf(
                    child: Builder(
                      builder: (BuildContext cardContext) => Material(
                        color: kOnBoardingPrimaryColor,
                        borderRadius: BorderRadius.circular(cardRadius),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(cardRadius),
                          onTap: () {
                            _cubit.setUserWantsToRegister();

                            if (widget.onRegisterTap != null) {
                              final RenderBox? rb =
                                  cardContext.findRenderObject() as RenderBox?;
                              if (rb != null) {
                                final Offset globalTopLeft = rb.localToGlobal(
                                  Offset.zero,
                                );
                                final Rect globalRect = globalTopLeft & rb.size;
                                widget.onRegisterTap!(globalRect, cardRadius);
                              } else {
                                _cubit.nextScreen();
                              }
                            } else {
                              _cubit.nextScreen();
                            }
                          },
                          child: Container(
                            height: 100,
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            alignment: Alignment.center,
                            child: Text(
                              LocaleKeys.create_new_salon_account.tr(),
                              textAlign: TextAlign.center,
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Login card (secondary) - outlined style
                  Skeleton.leaf(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(cardRadius),
                        onTap: () {
                          OnboardingStorageHelper.setOnboardingShown();
                          AutoRouter.of(context).replace(const LoginRoute());
                        },
                        child: Container(
                          height: 100,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(cardRadius),
                            border: Border.all(
                              color: kOnBoardingPrimaryColor,
                              width: 1.5,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.center,
                          child: Text(
                            LocaleKeys.login.tr(),
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge?.copyWith(
                              color: kOnBoardingPrimaryColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  const SizedBox(height: 20),
                ],
              ),
            ),

            Positioned(
              top: 48,
              left: isArabic ? null : 16,
              right: isArabic ? 16 : null,
              child: LanguageSelectorWidget(
                selectedLanguageCode: context.locale.languageCode,
                onLanguageChanged: (String languageCode) {
                  context.setLocale(Locale(languageCode));
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
