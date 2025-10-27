import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_page_data_model.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_controls.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_page_content.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:three_poles_core_app/data.dart';

@RoutePage()
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => OnboardingViewState();
}

class OnboardingViewState extends State<OnboardingView> {
  late Locale currentLocale = context.locale;
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.page?.round() != _currentPage) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onBackPressed() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _onNextPressed() {
    if (_currentPage < 3 - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      () async {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_onboarding_shown', true);
        if (context.mounted) {
          AutoRouter.of(context).replace(const LoginRoute());
        }
      }();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  currentLocale = currentLocale.reversedLocale;

                  await LanguageHelper.updateLanguage(
                    context: context,
                    languageCode: currentLocale.languageCode,
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: Text(
                        LocaleKeys.another_locale.tr(),
                        style: context.textTheme.bodyLarge,
                      ),
                    ),

                    Text(
                      Country.parse(
                        currentLocale.reversedLocale.isArabic ? 'SA' : 'US',
                      ).flagEmoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: OnboardingPageDataModel.getPages.length,
                itemBuilder: (BuildContext context, int index) =>
                    OnboardingPageContent(
                      data: OnboardingPageDataModel.getPages[index],
                      isActive: _currentPage == index,
                    ),
              ),
            ),
            const SizedBox(height: 30),
            OnboardingControls(
              currentPage: _currentPage,
              pageCount: OnboardingPageDataModel.getPages.length,
              onBackPressed: _onBackPressed,
              onNextPressed: _onNextPressed,
            ),
          ],
        ),
      ),
    ),
  );
}
