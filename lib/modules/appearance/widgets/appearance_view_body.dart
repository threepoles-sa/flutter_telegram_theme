import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_color_picker.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_gallery_section.dart';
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
      const AppearanceColorPicker(),
      const AppearanceSectionDivider(),
      AppearanceGallerySection(settings: settings),
      const AppearanceSectionDivider(),
      AppearanceWelcomeTextField(settings: settings),
      const AppearanceSectionDivider(),
    ],
  );
}

class AppearanceSectionDivider extends StatelessWidget {
  const AppearanceSectionDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(
    height: 32,
    thickness: 1,
    indent: 4,
    endIndent: 4,
    color: context.appColors.outline,
  );
}
