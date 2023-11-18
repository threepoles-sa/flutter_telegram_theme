library app_constants;

import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:pinput/pinput.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'app_strings.dart';

const kAppFont = 'Cairo';
const kEmailDomain = "@salon.com";
const kBorderRadius = 16.0;
const kRadius = 25.0;
const kTimeBorderRadius = 10.0;
const kSpacing = 16.0;
const kBoxCornerRadius = 18.0;
const kTextFieldWidth = 100.0;
const double kDefaultPadding = 20.0;
const double kMainButtonWidth = 100;
const double kMainButtonHeight = 120;
const double kMinCardHeight = 120;
const double kMainFontSize = 50;
const double kFontSize = 25;
const double kMainButtonFontSize = 32;
const double kAppbarHeight = 80;
const double kProfileAppbarHeight = 150;
const transitionDuration = Duration(milliseconds: 400);

const kFontColorPallets = [
  Color.fromRGBO(84, 82, 91, 1),
  Color.fromRGBO(108, 107, 112, 1),
  Color.fromRGBO(173, 178, 188, 1),
];

const kNavBarHeight = 56.0;
const kSlideWidgetHeight = 110.0;
const kBlackColor = Color(0xFF101010);
const kSecondaryColor = Color(0xFF8B94BC);
const kGreenColor = Color(0xFF51DC6B);
const kLightGreenColor = Color(0xFFE9FFC2);
const kRedColor = Color(0xFFE92E30);
const kRedBrighter = Color(0xB0FFB6B6);
const kPinkColor = Color(0xFFDA0C81);
const kGrayColor = Color(0xFF989898);
const kDarkGrayColor = Color(0xFF7F7F7F);
const kLightGrayColor = Color(0xFFC8C7C7);
const kItemBackgroundColor = Color(0XFFF4F4F4);
const kCardBorderColor = Color(0xFFEEEDED);
const kInputBorderColor = Color(0x5516677a);
const kYellow = Color(0xFFFEBF21);
const kLightYellow = Color(0xFFFFFFD0);
const kPrimaryColor = Color(0xFF16677a);
const kPrimaryColorBrighterOld = Color(0xFFE3F6FA);
const kPrimaryColorBrighter = Color(0xFFEFF5F6);
const kBrownColor = Color(0xFF3F2305);
const kBrownColorBrighter = Color(0xFFF2EAD3);
const kBlueColor = Color(0xFF00A9FF);


const kTabBarViewProperties = TabBarViewProperties(
  physics: BouncingScrollPhysics(),
);
final kDefaultPinTheme = PinTheme(
  width: 56,
  height: 56,
  textStyle: const TextStyle(
      fontSize: 20, color: kPrimaryColor, fontWeight: FontWeight.w600),
  decoration: BoxDecoration(
    border: Border.all(color: kGrayColor),
    borderRadius: BorderRadius.circular(12),
  ),
);
final kSubmittedPinTheme = kDefaultPinTheme.copyWith(
  decoration: BoxDecoration(
    border: Border.all(color: kPrimaryColor, width: 2),
    borderRadius: BorderRadius.circular(12),
  ),
);

final kTabBarProperties = TabBarProperties(
  indicatorColor: kPrimaryColor,
  indicatorPadding: const EdgeInsets.only(bottom: 0, right: 16, left: 16),
  labelColor: kPrimaryColor,
  unselectedLabelColor: kBlackColor,
  margin: const EdgeInsets.all(12),
  background: Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12.0),
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.blueGrey.withOpacity(0.2),
          offset: const Offset(0.0, 0.0), //(x,y)
          blurRadius: 6.0,
        ),
      ],
    ),
  ),
);
final kMainTabBarProperties = TabBarProperties(
  // indicatorColor: Colors.white.withOpacity(0.7),
  indicatorPadding: const EdgeInsets.only(bottom: 0, right: 16, left: 16),
  labelColor: kPrimaryColor,
  unselectedLabelColor: Colors.white,
  margin: const EdgeInsets.only(top: 12, left: 12, right: 12, bottom: 4),
  indicator: BoxDecoration(
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    color: Colors.white.withOpacity(0.8),
  ),
);
const kPrimarySwatch = MaterialColor(0xFFF04E23, {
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
const kCanvasColor = Colors.white;
const kAppBarTheme = AppBarTheme(
      backgroundColor: Colors.white,
      titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: kFontSize,
          fontWeight: FontWeight.bold),
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: kPrimaryColor,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      iconTheme: IconThemeData(
        color: Colors.black, //change your color here
      ),
    ),
    kInputDecorationTheme = InputDecorationTheme(
        fillColor: Colors.transparent,
        // contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
        ),
        // fillColor: Color.fromRGBO(246, 246, 246, 1),
        labelStyle: TextStyle(color: kBlackColor));

const kIconTheme = IconThemeData(
  color: kPrimaryColor,
);

const kContainerDecoration = BoxDecoration(
  borderRadius: BorderRadius.only(
      topLeft: Radius.circular(12), topRight: Radius.circular(12)),
  color: Colors.white,
);

const kContainerBrightDecoration = BoxDecoration(
  borderRadius: kDefaultRadius,
  color: kPrimaryColorBrighter,
);

const kContainerCircleDecoration = BoxDecoration(
  borderRadius: BorderRadius.all(Radius.circular(50)),
);

const kMainTextFieldDecoration = InputDecoration(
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
    hintStyle: TextStyle());

const kTimeTextFieldDecoration = InputDecoration(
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
    hintStyle: TextStyle());

const kTextFieldDecoration = InputDecoration(
    fillColor: Color(0xffffffff),
    filled: true,
    contentPadding: EdgeInsets.symmetric(vertical: 1.0, horizontal: 1.0),
    border: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.transparent),
      borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xffffffff)),
      borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xffffffff)),
      borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
    ),
    hintStyle: TextStyle());

const kCardTopCornerDecoration = BoxDecoration(
  borderRadius: BorderRadius.only(
    topLeft: Radius.circular(12),
    bottomRight: Radius.circular(12),
  ),
);

// Currency format
final NumberFormat kCurrencyFormat = kIsWeb
    ? NumberFormat.simpleCurrency(name: '', decimalDigits: 0)
    : NumberFormat.simpleCurrency(
        name: '',
      );

const kTextButtonStyle = TextStyle(
  color: kPrimaryColor,
  fontSize: 16,
);

const kVerticalSpace = SizedBox(height: 20);
const kHorizontalSpace = SizedBox(width: 20);
const kDefaultRadius = BorderRadius.all(Radius.circular(25));

Widget kFlightShuttleBuilder(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  return DefaultTextStyle(
    style: DefaultTextStyle.of(toHeroContext).style,
    child: toHeroContext.widget,
  );
}

/// This list for determining the available countries in IntlPhoneField
const List<Country> kCountries = [
  Country(
    name: "Saudi Arabia",
    nameTranslations: {
      "sk": "Saudská Arábia",
      "se": "Saudi-Arábia",
      "pl": "Arabia Saudyjska",
      "no": "Saudi-Arabia",
      "ja": "サウジアラビア",
      "it": "Arabia Saudita",
      "zh": "沙特阿拉伯",
      "nl": "Saoedi-Arabië",
      "de": "Saudi-Arabien",
      "fr": "Arabie saoudite",
      "es": "Arabia Saudí",
      "en": "Saudi Arabia",
      "pt_BR": "Arábia Saudita",
      "sr-Cyrl": "Саудијска Арабија",
      "sr-Latn": "Saudijska Arabija",
      "zh_TW": "沙烏地阿拉",
      "tr": "Suudi Arabistan",
      "ro": "Arabia Saudită",
      "ar": "السعودية",
      "fa": "عربستان سعودی",
      "yue": "沙地阿拉伯"
    },
    // flag: "🇸🇦",
    flag: '',
    code: "SA",
    dialCode: "966",
    minLength: 9,
    maxLength: 9,
  ),
];

// RGL is abbreviation of Responsive Grid List
const kMinItemWidthRGL = 300.0;
const kMaxItemsPerRowRGL = 2;
const kVerticalGridSpacingRGL = 5.0;
final kListViewBuilderOptionsRGL = ListViewBuilderOptions(
  shrinkWrap: true,
  physics: const BouncingScrollPhysics(),
  padding: const EdgeInsets.only(bottom: 50, top: 8),
);

const kImageDecorationColorFilter =
    ColorFilter.mode(kPrimaryColorBrighter, BlendMode.dstATop);

final kPersonPlaceholder =
    Image.asset(AppStrings.personPlaceholder, fit: BoxFit.cover);
final salonPlaceholder = Image.asset(
  AppStrings.salonPlaceholder,
  fit: BoxFit.cover,
);
final kSalonBlackPlaceholder = Image.asset(
  AppStrings.salonBlackPlaceholder,
  fit: BoxFit.cover,
);
final kServicePlaceholder =
    Image.asset(AppStrings.servicePlaceholder, fit: BoxFit.cover);

final personPlaceholder =
    Image.asset(AppStrings.personPlaceholder, fit: BoxFit.cover);

final salonBlackPlaceholder = Image.asset(
  AppStrings.salonBlackPlaceholder,
  fit: BoxFit.cover,
);
final servicePlaceholder =
    Image.asset(AppStrings.servicePlaceholder, fit: BoxFit.cover);

final kBottomSheetTopLine = Center(
  child: Padding(
    padding: const EdgeInsets.only(top: 13),
    child: Container(
      decoration: kContainerCircleDecoration.copyWith(color: kGrayColor),
      height: 5,
      width: 80,
    ),
  ),
);

const kCashIcon = FontAwesomeIcons.moneyBill1;
const kCreditIcon = FontAwesomeIcons.creditCard;

/// Default app settings
const kDefaultLanguage = 'ar';
const kDefaultDateTimeFormat = 'yyyy-MM-dd'; // 2023-12-30
const kDefaultTimeFormat = 'h:mm a'; // 12:59 PM

const kBodyTitle =
    TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kBlackColor);
const kSheetPadding = EdgeInsets.symmetric(horizontal: 15, vertical: 8);

const kTagTextStyle = TextStyle(
  color: kPrimaryColor,
  fontSize: 10,
  fontWeight: FontWeight.w600,
  fontFamily: kAppFont,
);

const kEmptyIcon = Icon(
  Icons.horizontal_rule,
  color: kGrayColor,
);

final List<TextInputFormatter> kPhoneNumberFormatter = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp('[0-9]')),
];

const EdgeInsets kScaffoldPadding = EdgeInsets.all(14);
