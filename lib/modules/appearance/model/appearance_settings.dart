import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:salon_template/core/utils/google_place_url_utils.dart';
import 'package:salon_template/modules/appearance/model/salon_attribute.dart';

class AppearanceSettings extends Equatable {
  const AppearanceSettings({
    this.logoAttribute,
    this.themeColor,
    this.welcomeText,
    this.galleryAttributes = const <SalonAttribute>[],
    this.googlePlaceId,
    this.invoiceTemplateId,
  });

  final SalonAttribute? logoAttribute;
  final Color? themeColor;
  final String? welcomeText;
  final List<SalonAttribute> galleryAttributes;
  final String? googlePlaceId;

  /// The ID of the invoice template currently in use, if any.
  final String? invoiceTemplateId;

  String? get logoUrl => logoAttribute?.attributeValue;

  List<String> get galleryImages => galleryAttributes
      .map((SalonAttribute attr) => attr.attributeValue)
      .toList();

  AppearanceSettings copyWith({
    SalonAttribute? logoAttribute,
    Color? themeColor,
    String? welcomeText,
    List<SalonAttribute>? galleryAttributes,
    String? googlePlaceId,
    String? invoiceTemplateId,
    bool clearLogo = false,
    bool clearGooglePlaceId = false,
  }) => AppearanceSettings(
    logoAttribute: clearLogo ? null : (logoAttribute ?? this.logoAttribute),
    themeColor: themeColor ?? this.themeColor,
    welcomeText: welcomeText ?? this.welcomeText,
    galleryAttributes: galleryAttributes ?? this.galleryAttributes,
    invoiceTemplateId: invoiceTemplateId ?? this.invoiceTemplateId,
    googlePlaceId: clearGooglePlaceId
        ? null
        : (googlePlaceId ?? this.googlePlaceId),
  );

  static const AppearanceSettings empty = AppearanceSettings();

  factory AppearanceSettings.fromAttributes(List<SalonAttribute> attributes) {
    final SalonAttribute? logo = attributes.logo;
    final List<SalonAttribute> gallery = attributes.gallery;
    final SalonAttribute? slug = attributes.slug;
    final SalonAttribute? primaryColor = attributes.primaryColor;
    final SalonAttribute? invoiceTemplateId = attributes.invoiceTemplateId;

    final SalonAttribute? googlePlaceAttr = attributes
        .where(
          (SalonAttribute attr) =>
              attr.attributeName == SalonAttribute.googlePlaceIdKey,
        )
        .firstOrNull;

    Color? themeColor;
    if (primaryColor != null && primaryColor.attributeValue.isNotEmpty) {
      themeColor = _parseColor(primaryColor.attributeValue);
    }

    // Convert stored place ID to displayable URL for the text field
    String? googlePlaceUrl;
    if (googlePlaceAttr?.attributeValue != null &&
        googlePlaceAttr!.attributeValue.isNotEmpty) {
      googlePlaceUrl = GooglePlaceUrlUtils.placeIdToUrl(
        googlePlaceAttr.attributeValue,
      );
    }

    return AppearanceSettings(
      logoAttribute: logo,
      themeColor: themeColor,
      welcomeText: slug?.attributeValue,
      galleryAttributes: gallery,
      googlePlaceId: googlePlaceUrl,
      invoiceTemplateId: invoiceTemplateId?.attributeValue,
    );
  }

  static Color? _parseColor(String hexString) {
    try {
      String hex = hexString.replaceAll('#', '');
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return null;
    }
  }

  factory AppearanceSettings.mock() => const AppearanceSettings(
    logoAttribute: null,
    themeColor: Color(0xFF008080),
    welcomeText: 'Welcome to our salon!',
    galleryAttributes: <SalonAttribute>[],
    googlePlaceId: null,
    invoiceTemplateId: null,
  );

  @override
  List<Object?> get props => <Object?>[
    logoAttribute,
    themeColor,
    welcomeText,
    galleryAttributes,
    googlePlaceId,
    invoiceTemplateId,
  ];
}
