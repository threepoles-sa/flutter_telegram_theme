import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_color_picker.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_gallery_section.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_google_place_section.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_logo_section.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_welcome_text_field.dart';

class AppearanceViewBody extends StatelessWidget {
  const AppearanceViewBody({required this.settings, super.key});

  final AppearanceSettings settings;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      AppearanceLogoSection(settings: settings),
      const AppearanceSectionDivider(),
      AppearanceColorPicker(settings: settings),
      const AppearanceSectionDivider(),
      AppearanceGallerySection(settings: settings),
      const AppearanceSectionDivider(),
      AppearanceWelcomeTextField(settings: settings),
      const AppearanceSectionDivider(),
      AppearanceGooglePlaceSection(settings: settings),
    ],
  );
}

class AppearanceSectionDivider extends StatelessWidget {
  const AppearanceSectionDivider({super.key});

  @override
  Widget build(BuildContext context) => const Divider(
    height: 32,
    thickness: 1,
    indent: 4,
    endIndent: 4,
    color: kWhiteColor200,
  );
}
