library;

import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:pinput/pinput.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/smooth_hero_shuttle.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/models/password_requirement.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';

const String kAppFont = 'DinNext';
const String kFallbackEmoji = 'FallbackEmoji';

const String kEmailDomain = '@salon.com';
const double kBorderRadius = 8.0;
const double kInputBorderRadius = 8.0;
const double kRadius = 8.0;
const double kTimeBorderRadius = 10.0;
const double kSpacing = 16.0;
const double kBoxCornerRadius = 18.0;
const double kTextFieldWidth = 100.0;
const double kDefaultPadding = 20.0;
const double kMainButtonWidth = 100;
const double kButtonHeight = 56;
const double kMinCardHeight = 160;
const double kMainFontSize = 50;
const double kFontSize = 25;
const double kMainButtonFontSize = 32;
const double kAppbarHeight = 80;
const double kProfileAppbarHeight = 150;
const double kNavBarHeight = 56.0;
const double kSlideWidgetHeight = 110.0;
const Duration kSlowTransitionDuration = Duration(milliseconds: 500);
const Duration kTransitionDuration = Duration(milliseconds: 400);
const Duration kAnimationDuration = Duration(milliseconds: 250);
const Duration kFastAnimationDuration = Duration(milliseconds: 150);

// Locales (language code only for translation files compatibility)
const Locale kArLocale = Locale('ar'); // Arabic
const Locale kEnLocale = Locale('en'); // English
const Locale kFrLocale = Locale('fr'); // French
const Locale kUrLocale = Locale('ur'); // Urdu
const Locale kTrLocale = Locale('tr'); // Turkish
const Locale kTlLocale = Locale('tl'); // Tagalog
const Locale kCebLocale = Locale('ceb'); // Cebuano

// Supported locales list - ADD NEW LANGUAGES HERE ONLY
const List<Locale> kSupportedLocales = <Locale>[
  kArLocale,
  kEnLocale,
  kFrLocale,
  kUrLocale,
  kTrLocale,
  kTlLocale,
  kCebLocale,
];

const List<Color> kFontColorPallets = <Color>[
  Color.fromRGBO(84, 82, 91, 1),
  Color.fromRGBO(108, 107, 112, 1),
  Color.fromRGBO(173, 178, 188, 1),
];

// Colors

// White shades
const Color kWhiteColor = Color(0xFFFFFFFF);
const Color kWhiteColor50 = Color(0xFFFBFBFB);
const Color kWhiteColor100 = Color(0xFFF8F8F8);
const Color kWhiteColor200 = Color(0xFFEEEEEE);
const Color kWhiteColor300 = Color(0xFFD6D6D6);
const Color kWhiteColor400 = Color(0xFFFDFDFD);
const Color kFieldFillColor = Color(0xbbffffff);

// Dark White shades
const Color kDarkWhiteColor = Color(0xFFA5A5A5);
const Color kDarkWhiteColor400 = Color(0xFFA5A5A5);
const Color kDarkWhiteColor500 = Color(0xFF666666);

// Gray shades
const Color kGrayColor = Color(0xFF989898);
const Color kGrayColor500 = Color(0xFF727272);
const Color kLightGrayColor = Color(0xFFC8C7C7);
const Color kLighterGrayColor = Color(0xFFEFEFF0);

const Color kLightGrayF2 = Color(0xFFF2F2F2);

// Soft gray-blue used in UI accents
const Color kSoftGrayBlue = Color(0xFFDEE5E5); // #DEE5E5

// Black shades
const Color kBlackColor = Colors.black;
const Color kBlackColor900 = Color(0xFF565656);
const Color kBlackColor800 = Color(0xFF7E7E7E);
const Color kBlackColor750 = Color(0xFFCDCDCD);
const Color kBlackColor700 = Color(0xFFD9D9D9);
const Color kBlackColor600 = Color(0xFFE6E6E6);
const Color kBlackColor500 = Color(0xFFF7F7F7);

// Green shades
const Color kGreenColor = Color(0xFF2BC761);
const Color kGreenColor100 = Color(0xFFEAF9EF);
const Color kLightGreenColor = Color(0xFFAFD3CE);
const Color kDarkGreenColor = Color(0xFF59A096);
const Color kTealColor = Color(0xFF67B8AC);
const Color kTealColor100 = Color(0xFFD9EAE7);

// Red shades
const Color kRedColor = Color(0xFFFF3D35);
const Color kRedBrighter = Color(0xB0FFB6B6);
const Color kRed300 = Color(0xFFFF9490);
const Color kRed100 = Color(0xFFFFECEB);

// Orange shades
const Color kOrangeColor = Color(0xFFFF9526);
const Color kOrangeColor200 = Color(0xFFFFA629);
const Color kOrangeColor300 = Color(0xFF996419); // darker shade added
const Color kOrangeColor100 = Color(0xFFFFF4E9);

// Pink shades
const Color kPinkColor = Color(0xFFDA0C81);

// Yellow shades
const Color kYellow = Color(0xFFFEBF21);
const Color kLightYellow = Color(0xFFFFFFD0);

// Primary colors
const Color kPrimaryColor = kLightGreenColor;
const Color kPrimaryColor50 = Color(0xFFFBFBFB);
const Color kPrimaryColor100 = Color(0xFFF7FBFA);
const Color kPrimaryColor200 = Color(0xFFDEEDEB);
const Color kPrimaryColor300 = Color(0xFFD3E7E4);
const Color kPrimaryColorBrighterOld = Color(0xFFE3F6FA);
const Color kPrimaryColorBrighter = kLightGreenColor;
const Color kPrimaryColorDark = kDarkGreenColor;
// Alternate primary shade requested: #DFEDEB
const Color kPrimaryColorAlt = Color(0xFFDFEDEB);
const Color kOnBoardingPrimaryColor = Color(0xFF111828);

// Promo/Elevated button gradient colors
const Color kAIGradientStart = Color(0xFFFFFA8C);
const Color kAIGradientMiddle = Color(0xFF923ED5);
const Color kAIGradientEnd = Color(0xFF3BC5D8);

const Gradient kAIButtonGradient = LinearGradient(
  // 97.09deg maps to pointing right and slightly down
  begin: Alignment(-0.99, -0.12),
  end: Alignment(0.99, 0.12),
  colors: <Color>[kAIGradientStart, kAIGradientMiddle, kAIGradientEnd],
  // -8.52%, 55.26%, 120.37%
  stops: <double>[-0.0852, 0.5526, 1.2037],
);

// Secondary colors
const Color kSecondaryColor = kDarkWhiteColor;

// Brown shades
const Color kBrownColor = Color(0xFF3F2305);
const Color kBrownColorBrighter = Color(0xFFF2EAD3);

// Blue shades
const Color kBlueColor = Color(0xFF2283FA);
const Color kBlueColor500 = Color(0xFF2193b0);
const Color kBlue400 = Color.fromARGB(255, 99, 155, 219);
const Color kBlue200 = Color(0xFF77B4DC);
const Color kBlue100 = Color(0xFFD2E6F7);

// Purple shades
const Color kPurpleColor = Color(0xFF5756D2);
const Color kPurple500 = Color(0xFF7C78E6);
const Color kPurple300 = Color(0xFF8E8AEF);

// Miscellaneous
const Color kTransparent = Colors.transparent;
const Color kInputBackgroundColor = Color(0xFFF9F9F9);
const Color kItemBackgroundColor = Color(0XFFF4F4F4);
const Color kCardBorderColor = Color(0xFFEEEDED);

const ColorScheme kColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: kPrimaryColor,
  onPrimary: kBlackColor,
  secondary: kSecondaryColor,
  onSecondary: kBlackColor,
  error: kRedColor,
  errorContainer: kRedBrighter,
  onError: kBlackColor,
  surface: kWhiteColor,
  onSurface: kBlackColor,
  outline: kBlackColor600,
);

const TabBarViewProperties kTabBarViewProperties = TabBarViewProperties(
  physics: BouncingScrollPhysics(),
);
const PinTheme kDefaultPinTheme = PinTheme(
  width: 56,
  height: 56,
  textStyle: TextStyle(
    fontSize: 18,
    color: kBlackColor,
    fontWeight: FontWeight.w600,
  ),
  margin: EdgeInsets.zero,
  decoration: BoxDecoration(
    color: kLighterGrayColor,
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
);
final PinTheme kSubmittedPinTheme = kDefaultPinTheme.copyWith(
  width: 56,
  height: 56,
  decoration: BoxDecoration(
    border: Border.all(color: kPrimaryColor, width: 2),
    borderRadius: BorderRadius.circular(12),
  ),
);
final PinTheme kFocusedPinTheme = kDefaultPinTheme.copyWith(
  width: 56,
  height: 56,
  decoration: BoxDecoration(
    border: Border.all(color: kPrimaryColor, width: 2),
    color: kWhiteColor,
    borderRadius: BorderRadius.circular(12),
  ),
);

final TabBarProperties kTabBarProperties = TabBarProperties(
  indicatorColor: kPrimaryColor,
  indicatorPadding: const EdgeInsets.only(bottom: 0, right: 16, left: 16),
  labelColor: kPrimaryColor,
  unselectedLabelColor: kBlackColor,
  margin: const EdgeInsets.all(12),
  background: Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12.0),
      color: kWhiteColor,
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Colors.blueGrey.withOpacity(0.2),
          offset: const Offset(0.0, 0.0), //(x,y)
          blurRadius: 6.0,
        ),
      ],
    ),
  ),
);
final TabBarProperties kMainTabBarProperties = TabBarProperties(
  // indicatorColor: kWhiteColor.withOpacity(0.7),
  indicatorPadding: const EdgeInsets.only(bottom: 0, right: 16, left: 16),
  labelColor: kPrimaryColor,
  unselectedLabelColor: kWhiteColor,
  margin: const EdgeInsets.only(top: 12, left: 12, right: 12, bottom: 4),
  indicator: BoxDecoration(
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    color: kWhiteColor.withOpacity(0.8),
  ),
);
const MaterialColor kPrimarySwatch = MaterialColor(0xFFF04E23, <int, Color>{
  50: Color(0xFF16677a),
  100: Color(0xFF16677a),
  200: Color(0xFF16677a),
  300: Color(0xFF16677a),
  400: Color(0xFF16677a),
  500: Color(0xFF16677a),
  600: Color(0xFF16677a),
  700: Color(0xFF16677a),
  800: Color(0xFF16677a),
  900: Color(0xFF16677a),
});
const Color kCanvasColor = kWhiteColor;
const AppBarTheme kAppBarTheme = AppBarTheme(
  backgroundColor: kPrimaryColor100,
  elevation: 0,
  centerTitle: false,
  surfaceTintColor: kWhiteColor,
  titleTextStyle: TextStyle(
    color: kBlackColor,
    fontSize: kFontSize,
    fontWeight: FontWeight.bold,
    fontFamily: kAppFont,
  ),
  systemOverlayStyle: SystemUiOverlayStyle(
    statusBarBrightness: Brightness.light,
    statusBarIconBrightness: Brightness.dark,
    statusBarColor: kPrimaryColor,
  ),
  iconTheme: IconThemeData(color: kBlackColor),
);
const InputDecorationTheme kInputDecorationTheme = InputDecorationTheme(
  fillColor: Colors.transparent,
  // contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
    borderSide: BorderSide(color: kWhiteColor200),
  ),
  outlineBorder: BorderSide(color: kWhiteColor200),
  // fillColor: Color.fromRGBO(246, 246, 246, 1),
  labelStyle: TextStyle(color: kBlackColor900),

  hintStyle: TextStyle(color: kWhiteColor200),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: kWhiteColor200),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: kWhiteColor200),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
);
const IconThemeData kIconTheme = IconThemeData(color: kBlackColor);

const BoxDecoration kContainerDecoration = BoxDecoration(
  borderRadius: kDefaultRadius,
  border: Border.fromBorderSide(BorderSide(color: kWhiteColor200, width: 1)),
  boxShadow: <BoxShadow>[BoxShadow(color: kTransparent)],
  color: kWhiteColor,
);

/// Theme-aware version of [kContainerDecoration].
/// Use this instead of [kContainerDecoration] to support dark mode.
BoxDecoration containerDecoration(BuildContext context) => BoxDecoration(
  borderRadius: kDefaultRadius,
  border: Border.fromBorderSide(
    BorderSide(color: context.appColors.outline, width: 1),
  ),
  boxShadow: <BoxShadow>[const BoxShadow(color: kTransparent)],
  color: context.appColors.surface,
);

const BoxDecoration kContainerBrightDecoration = BoxDecoration(
  borderRadius: kDefaultRadius,
  color: kPrimaryColorBrighter,
);

const BoxDecoration kContainerCircleDecoration = BoxDecoration(
  borderRadius: BorderRadius.all(Radius.circular(50)),
);

const InputDecoration kMainTextFieldDecoration = InputDecoration(
  fillColor: Color(0xbbffffff),
  filled: true,
  prefixIconColor: kLightGrayColor,
  contentPadding: EdgeInsets.symmetric(vertical: 1.0, horizontal: 18.0),
  border: OutlineInputBorder(
    borderSide: BorderSide(color: Color(0x5516677a)),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Color(0x5516677a)),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Color(0x5516677a)),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
  hintStyle: TextStyle(),
);

const InputDecoration kTimeTextFieldDecoration = InputDecoration(
  fillColor: Color(0xbbffffff),
  filled: true,
  prefixIconColor: kLightGrayColor,
  contentPadding: EdgeInsets.symmetric(vertical: 1.0, horizontal: 4.0),
  border: OutlineInputBorder(
    borderSide: BorderSide(color: Color(0x5516677a)),
    borderRadius: BorderRadius.all(Radius.circular(kTimeBorderRadius)),
  ),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Color(0x5516677a)),
    borderRadius: BorderRadius.all(Radius.circular(kTimeBorderRadius)),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Color(0x5516677a)),
    borderRadius: BorderRadius.all(Radius.circular(kTimeBorderRadius)),
  ),
  hintStyle: TextStyle(),
);

const InputDecoration kTextFieldDecoration = InputDecoration(
  fillColor: kWhiteColor,
  filled: true,
  contentPadding: EdgeInsets.symmetric(vertical: 1.0, horizontal: 1.0),
  border: OutlineInputBorder(
    borderSide: BorderSide(color: Colors.transparent),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: kWhiteColor),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: kWhiteColor),
    borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
  ),
  hintStyle: TextStyle(),
);

const InputDecoration kPhoneNumberFieldDecoration = InputDecoration(
  counterText: '',
  contentPadding: EdgeInsets.all(16.0),
  fillColor: kLighterGrayColor,
  focusColor: kLighterGrayColor,
  border: OutlineInputBorder(
    borderSide: BorderSide(color: kLightGrayColor),
    borderRadius: BorderRadius.all(Radius.circular(kInputBorderRadius)),
  ),
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: kLightGrayColor),
    borderRadius: BorderRadius.all(Radius.circular(kInputBorderRadius)),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: kLightGrayColor),
    borderRadius: BorderRadius.all(Radius.circular(kInputBorderRadius)),
  ),
);

const BoxDecoration kLinearGradientDecorationBrighter = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: <double>[0.1, 1], // Adjust the stop values as needed
    colors: <Color>[kPrimaryColor100, kWhiteColor],
  ),
);
const BoxDecoration kLinearGradientDecoration = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: <double>[0.1, 1], // Adjust the stop values as needed
    colors: <Color>[kPrimaryColor100, kWhiteColor100],
  ),
);

/// Theme-aware version of [kLinearGradientDecoration].
/// Use this instead of [kLinearGradientDecoration] to support dark mode.
BoxDecoration linearGradientDecoration(BuildContext context) => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: const <double>[0.1, 1],
    colors: <Color>[
      context.appColors.pageGradientStart,
      context.appColors.pageGradientEnd,
    ],
  ),
);

const ShapeDecoration kInputDecoration = ShapeDecoration(
  color: kInputBackgroundColor,
  shape: RoundedRectangleBorder(
    side: BorderSide(width: 1, color: kWhiteColor200),
    borderRadius: kDefaultRadius,
  ),
);

const ShapeBorder kSelectedCardShapeBorder = RoundedRectangleBorder(
  side: BorderSide(width: 1, color: kPrimaryColor),
  borderRadius: kDefaultRadius,
);

const ShapeBorder kUnSelectedCardShapeBorder = RoundedRectangleBorder(
  side: BorderSide(width: 1, color: kBlackColor600),
  borderRadius: kDefaultRadius,
);

const BoxDecoration kCardTopCornerDecoration = BoxDecoration(
  borderRadius: BorderRadius.only(
    topLeft: Radius.circular(12),
    bottomRight: Radius.circular(12),
  ),
);

// Currency format
final NumberFormat kCurrencyFormat = NumberFormat('#,##0.00', 'en_US');

const TextStyle kTextButtonStyle = TextStyle(
  color: kPrimaryColor,
  fontSize: 16,
);

const SizedBox kVerticalSpace = SizedBox(height: 20);
const SizedBox kHorizontalSpace = SizedBox(width: 20);
const BorderRadius kDefaultRadius = BorderRadius.all(Radius.circular(kRadius));

Widget kFlightShuttleBuilder(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) => SmoothHeroShuttle(
  animation: animation,
  flightDirection: flightDirection,
  fromHeroContext: fromHeroContext,
  toHeroContext: toHeroContext,
);

final ButtonStyle kElevatedOutlinedButtonTheme = ButtonStyle(
  shadowColor: WidgetStateProperty.all(kTransparent),
  minimumSize: WidgetStateProperty.all<Size>(
    const Size(double.infinity, kButtonHeight),
  ),
  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kRadius),
      side: const BorderSide(color: kBlackColor),
    ),
  ),
  backgroundColor: WidgetStateProperty.all<Color>(kWhiteColor),
  textStyle: WidgetStateProperty.all<TextStyle>(
    const TextStyle(
      fontFamily: kAppFont,
      fontSize: 17,
      fontWeight: FontWeight.w500,
      color: kBlackColor,
    ),
  ),

  // shadowColor: WidgetStateProperty.all(kTransparent),
  // Text color
  foregroundColor: WidgetStateProperty.all<Color>(
    kBlackColor,
  ), //text (and icon)
);

final ButtonStyle kDisabledElevatedButtonTheme = ButtonStyle(
  shadowColor: WidgetStateProperty.all(kTransparent),
  minimumSize: WidgetStateProperty.all<Size>(
    const Size(double.infinity, kButtonHeight),
  ),
  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kRadius),
      side: const BorderSide(color: kLightGrayColor),
    ),
  ),
  backgroundColor: WidgetStateProperty.all<Color>(kLightGrayColor),
  textStyle: WidgetStateProperty.all<TextStyle>(
    const TextStyle(
      fontFamily: kAppFont,
      fontSize: 17,
      fontWeight: FontWeight.w500,
      color: kGrayColor500,
    ),
  ),
  foregroundColor: WidgetStateProperty.all<Color>(kBlackColor),
);

final ButtonStyle kRedElevatedOutlinedButtonTheme = ButtonStyle(
  shadowColor: WidgetStateProperty.all(kTransparent),
  minimumSize: WidgetStateProperty.all<Size>(
    const Size(double.infinity, kButtonHeight),
  ),
  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kRadius),
      side: const BorderSide(color: kRedColor),
    ),
  ),
  backgroundColor: WidgetStateProperty.all<Color>(kWhiteColor),
  textStyle: WidgetStateProperty.all<TextStyle>(
    const TextStyle(
      fontFamily: kAppFont,
      fontSize: 17,
      fontWeight: FontWeight.w500,
      color: kRedColor,
    ),
  ),
  // shadowColor: WidgetStateProperty.all(kTransparent),
  // Text color
  foregroundColor: WidgetStateProperty.all<Color>(kRedColor), //text (and icon)
);

/// This list for determining the available countries in [IntlPhoneField]
const List<Country> kCountries = <Country>[
  Country(
    name: 'Saudi Arabia',
    nameTranslations: <String, String>{
      'sk': 'Saudská Arábia',
      'se': 'Saudi-Arábia',
      'pl': 'Arabia Saudyjska',
      'no': 'Saudi-Arabia',
      'ja': 'サウジアラビア',
      'it': 'Arabia Saudita',
      'zh': '沙特阿拉伯',
      'nl': 'Saoedi-Arabië',
      'de': 'Saudi-Arabien',
      'fr': 'Arabie saoudite',
      'es': 'Arabia Saudí',
      'en': 'Saudi Arabia',
      'pt_BR': 'Arábia Saudita',
      'sr-Cyrl': 'Саудијска Арабија',
      'sr-Latn': 'Saudijska Arabija',
      'zh_TW': '沙烏地阿拉',
      'tr': 'Suudi Arabistan',
      'ro': 'Arabia Saudită',
      'ar': 'السعودية',
      'fa': 'عربستان سعودی',
      'yue': '沙地阿拉伯',
    },
    // flag: "🇸🇦",
    flag: '',
    code: 'SA',
    dialCode: '966',
    minLength: 9,
    maxLength: 9,
  ),
];

// RGL is abbreviation of Responsive Grid List
const double kMinItemWidthRGL = 300.0;
const int kMaxItemsPerRowRGL = 2;
const double kVerticalGridSpacingRGL = 14.0;
const double kHorizontalGridSpacingRGL = 14.0;
const double kVerticalGridMargin = 14;
final ListViewBuilderOptions kListViewBuilderOptionsRGL =
    ListViewBuilderOptions(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 50, top: 8),
    );

final ListViewBuilderOptions kStaticListViewOptionsRGL = ListViewBuilderOptions(
  padding: EdgeInsets.zero,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
);

final SliverChildBuilderDelegateOptions kSliverChildBuilderDelegateOptionsRGL =
    SliverChildBuilderDelegateOptions();

const ColorFilter kImageDecorationColorFilter = ColorFilter.mode(
  kPrimaryColorBrighter,
  BlendMode.dstATop,
);

final Image kPersonPlaceholder = Image.asset(
  AppStrings.personPlaceholder,
  fit: BoxFit.cover,
);
final Image kSalonPlaceholder = Image.asset(
  AppStrings.salonPlaceholder,
  fit: BoxFit.cover,
);
final Image kSalonBlackPlaceholder = Image.asset(
  AppStrings.salonBlackPlaceholder,
  fit: BoxFit.cover,
);
final Image kServicePlaceholder = Image.asset(
  AppStrings.servicePlaceholder,
  fit: BoxFit.cover,
);

final Center kBottomSheetTopLine = Center(
  child: Padding(
    padding: const EdgeInsets.only(top: 13),
    child: Container(
      decoration: kContainerCircleDecoration.copyWith(color: kLightGrayColor),
      height: 5,
      width: 50,
    ),
  ),
);

const IconData kCashIcon = FontAwesomeIcons.moneyBill1;
const IconData kCreditIcon = FontAwesomeIcons.creditCard;

/// Default app settings
const String kDefaultLanguage = 'ar';
const String kDefaultDateTimeFormat = 'yyyy-MM-dd'; // 2023-12-30
const String kDefaultTimeFormat = 'h:mm a'; // 12:59 PM
const String kMMDD = 'MM-dd'; // 12-30
const String kYYMM = 'yy/MM';
const List<String> kAvailableDateTimeFormats = <String>[
  'yyyy-MM-dd',
  'dd-MM-yyyy',
  'MM-dd-yyyy',
  'yyyy/MM/dd',
  'dd/MM/yyyy',
  'MM/dd/yyyy',
  'yyyy.MM.dd',
  'dd.MM.yyyy',
  'MM.dd.yyyy',
];

const TextStyle kBodyTitle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.bold,
  color: kBlackColor,
);
const EdgeInsets kSheetPadding = EdgeInsets.symmetric(
  horizontal: 15,
  vertical: 8,
);

const TextStyle kTagTextStyle = TextStyle(
  color: kPrimaryColor,
  fontSize: 10,
  fontWeight: FontWeight.w600,
  fontFamily: kAppFont,
);

const Icon kEmptyIcon = Icon(Icons.horizontal_rule, color: kTransparent);

final List<TextInputFormatter> kPhoneNumberFormatter = <TextInputFormatter>[
  // FilteringTextInputFormatter.allow(RegExp('[0-9]')),
  FilteringTextInputFormatter.digitsOnly,
  // LengthLimitingTextInputFormatter(9),
];
final List<TextInputFormatter> kPriceFormatter = <TextInputFormatter>[
  PriceInputFormatter(),
];

const EdgeInsets kScaffoldPadding = EdgeInsets.all(14);

/// Map of all showcases in the application
/// Key is page page name : Value is map of showcase id inside the page and if the user saw it or not
const Map<String, Map<String, bool>> kShowCases = <String, Map<String, bool>>{
  // ReservationsHistory.name: <String, bool>{
  //   'reservations_date_filter': false,
  //   'reservations_status_filter': false,
  // },
  ReservationManagementRoute.name: <String, bool>{
    'services_search': false,
    'services_sort': false,
    'services_filter': false,
    'services_add': false,
    'services_edit': false,
    'services_delete': false,
  },
};

const SizedBox kEmptyWidget = SizedBox.shrink();
const Icon kEmptyIconData = Icon(Icons.add, size: 0, color: Colors.transparent);
const TextSpan kMandatoryField = TextSpan(
  text: ' *',
  style: TextStyle(
    color: kRedColor,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 0,
  ),
);

const AxisTitles kEmptyAxisTitles = AxisTitles(
  sideTitles: SideTitles(showTitles: false),
);

/// Default values for pagination.
const int kPerPage = 30;

/// Null [User] object.
User kNullUser = User(name: AppStrings.nullValue, phoneNumber: '+966000000000');

/// Null [Salon] object.
Salon kNullSalon = Salon(
  name: AppStrings.nullValue,
  specialists: <String>[],
  services: <String>[],
  servicesPackages: <String>[],
  weekDays: <WeekDay>[],
);

const EdgeInsetsDirectional kVerticalListViewPadding =
    EdgeInsetsDirectional.only(top: 20, bottom: 60);

const Gap kGap0 = Gap(0);
const Gap kGap5 = Gap(5);
const Gap kGap8 = Gap(8);
const Gap kGap10 = Gap(10);
const Gap kGap14 = Gap(14);
const Gap kGap15 = Gap(15);
const Gap kGap20 = Gap(20);
const Gap kGap25 = Gap(25);
const Gap kGap30 = Gap(30);
const Gap kGap35 = Gap(35);
const Gap kGap40 = Gap(40);
const Gap kGap50 = Gap(50);
const Gap kGap60 = Gap(60);
const Gap kGap100 = Gap(100);

const MaxGap kMaxGap0 = MaxGap(0);
const MaxGap kMaxGap5 = MaxGap(5);
const MaxGap kMaxGap8 = MaxGap(8);
const MaxGap kMaxGap10 = MaxGap(10);
const MaxGap kMaxGap15 = MaxGap(15);
const MaxGap kMaxGap20 = MaxGap(20);
const MaxGap kMaxGap25 = MaxGap(25);
const MaxGap kMaxGap30 = MaxGap(30);
const MaxGap kMaxGap35 = MaxGap(35);
const MaxGap kMaxGap40 = MaxGap(40);
const MaxGap kMaxGap50 = MaxGap(50);
const MaxGap kMaxGap60 = MaxGap(60);
const MaxGap kMaxGap100 = MaxGap(100);

const ValidatorOptions kPasswordValidatorOptions = ValidatorOptions(
  minLength: 8,
  requireNumbers: true,
  requireChars: true,
);

// Define password requirements as parameters
final List<PasswordRequirement> kPasswordRequirements = <PasswordRequirement>[
  PasswordRequirement(
    text: LocaleKeys.password_min_length.tr(),
    validator: (String password) => password.length >= 8,
  ),
  PasswordRequirement(
    text: LocaleKeys.password_has_characters.tr(),
    validator: (String password) => RegExp(r'[A-Za-z]').hasMatch(password),
  ),
  PasswordRequirement(
    text: LocaleKeys.password_has_number.tr(),
    validator: (String password) => RegExp(r'[0-9]').hasMatch(password),
  ),
];
