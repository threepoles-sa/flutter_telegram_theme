import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_picker/country_picker.dart' as country_picker;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/locale_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ListsView extends StatelessWidget {
  const ListsView({super.key});

  Widget getRowItem({
    required Function() onTap,
    required String title,
    required TextStyle textStyle,
    required IconData icon,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            width: double.infinity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsetsDirectional.only(
                    end: 8,
                  ),
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: kWhiteColor100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: kDarkWhiteColor500,
                  ),
                ),
                Text(
                  title,
                  textAlign: TextAlign.right,
                  style: textStyle,
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: kDarkWhiteColor400,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final TextStyle titleStyle = textTheme.titleMedium!.copyWith(
      fontWeight: FontWeight.w400,
    );
    final AppServices appServices = GetIt.I.get<AppServices>();
    final bool isUserSpecialist = appServices.isUserSpecialist;
    final Specialist? specialist = appServices.currentSpecialist;
    final Salon salon = appServices.currentSalon!;
    final StackRouter router = context.router;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: <double>[0.1, 1], // Adjust the stop values as needed
            colors: <Color>[kPrimaryColor100, kWhiteColor100],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 60),
          children: <Widget>[
            // 1- Title
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: 60.0,
                bottom: 16,
                start: 16,
              ),
              child: Text(
                LocaleKeys.the_list.tr(),
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // 2- User image
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                ),
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: kWhiteColor200,
                  backgroundImage: isUserSpecialist
                      ? specialist?.imageUrl == null
                          ? kPersonPlaceholder.image
                          : CachedNetworkImageProvider(
                              specialist?.imageUrl ?? '',
                            )
                      : (salon.imagePath.isEmpty ?? true)
                          ? kPersonPlaceholder.image
                          : CachedNetworkImageProvider(salon.imagePath ?? ''),
                ),
              ),
            ),

            // 3- User name
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 2,
                ),
                child: Text(
                  isUserSpecialist
                      ? specialist?.name ?? 'null'
                      : salon.name ?? 'null',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            // 4- Phone number
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 2,
                ),
                child: Text(
                  (isUserSpecialist
                          ? specialist?.phoneNumber ?? '966000000000'
                          : salon.phoneNumber ?? '966000000000')
                      .formatPhoneNumber,
                  textDirection: TextDirection.ltr,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: kDarkWhiteColor400,
                  ),
                ),
              ),
            ),

            // 5- My account title
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: 30.0,
                bottom: 12,
                start: 16,
              ),
              child: Text(
                LocaleKeys.my_account.tr(),
                style: textTheme.bodyLarge?.copyWith(
                  color: kDarkWhiteColor400,
                ),
              ),
            ),

            // 6- My account list
            //   6.1- Account information
            //   6.2- Purchase
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  // 6.1- Account information
                  getRowItem(
                    onTap: () => router.push(
                      AccountInformationRoute(
                        isUserSpecialist: isUserSpecialist,
                        salon: salon,
                        specialist: specialist,
                      ),
                    ),
                    title: LocaleKeys.account_data.tr(),
                    textStyle: titleStyle,
                    icon: Icons.person_2_outlined,
                  ),

                  // 6.2- Purchase
                  getRowItem(
                    onTap: () => router.push(const PurchasesRoute()),
                    title: LocaleKeys.purchases.tr(),
                    textStyle: titleStyle,
                    icon: Icons.shopping_cart_outlined,
                  ),
                ],
              ),
            ),

            // 7- Settings title
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: 30.0,
                bottom: 12,
                start: 16,
              ),
              child: Text(
                LocaleKeys.settings.tr(),
                style: textTheme.bodyLarge?.copyWith(
                  color: kDarkWhiteColor400,
                ),
              ),
            ),

            // 8- Settings list
            //   8.1- App settings
            //   8.2- Specialists management
            //   8.3- Services management
            //   8.4- Opening hours
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  // 8.1- App settings
                  getRowItem(
                    onTap: () => router.push(const AppSettingsRoute()),
                    title: LocaleKeys.app_settings.tr(),
                    textStyle: titleStyle,
                    icon: Icons.settings_outlined,
                  ),

                  // 8.2- Specialists management
                  getRowItem(
                    onTap: () =>
                        router.push(const SpecialistsManagementRoute()),
                    title: LocaleKeys.specialists.tr(),
                    textStyle: titleStyle,
                    icon: Icons.person_add_alt_1_outlined,
                  ),

                  // 8.3- Services management
                  getRowItem(
                    onTap: () => router.push(const ServicesManagementRoute()),
                    title: LocaleKeys.services_and_packages.tr(),
                    textStyle: titleStyle,
                    icon: Icons.playlist_add,
                  ),

                  // 8.4- Opening hours
                  getRowItem(
                    onTap: () => router.push(const OpeningHoursRoute()),
                    title: LocaleKeys.opening_hours.tr(),
                    textStyle: titleStyle,
                    icon: Icons.access_time_outlined,
                  ),
                ],
              ),
            ),

            // 9- Other title
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: 30.0,
                bottom: 12,
                start: 16,
              ),
              child: Text(
                LocaleKeys.other_k.tr(),
                style: textTheme.bodyLarge?.copyWith(
                  color: kDarkWhiteColor400,
                ),
              ),
            ),

            // 10- Other list
            //   10.1- Contact us
            //   10.2- Switch account
            //   10.3- Logout
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  // 10.1- Contact us
                  getRowItem(
                    onTap: () => launchUrl(
                      Uri.parse('https://wa.me/966542585793'),
                      mode: LaunchMode.externalApplication,
                    ),
                    title: LocaleKeys.contact_us.tr(),
                    textStyle: titleStyle,
                    icon: Icons.call_outlined,
                  ),

                  // 10.2- Switch account
                  getRowItem(
                    onTap: () => router.push(const SwitchAccountRoute()),
                    title: LocaleKeys.switch_account.tr(),
                    textStyle: titleStyle,
                    icon: Icons.swap_horiz_outlined,
                  ),

                  // 10.3- Logout
                  getRowItem(
                    onTap: () {},
                    title: LocaleKeys.sign_out.tr(),
                    textStyle: titleStyle.copyWith(color: kRedColor),
                    icon: Icons.logout_outlined,
                  ),
                ],
              ),
            ),

            // TODO: Remove this when the app is ready. production
            // Change app language
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                await LanguageHelper.updateLanguage(
                  context: context,
                  languageCode: context.locale.reversedLocale.languageCode,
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
                      style: textTheme.bodyLarge,
                    ),
                  ),

                  // Locale icon
                  Text(
                    country_picker.Country.parse(
                      'SA',
                    ).flagEmoji,
                    style: const TextStyle(
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
