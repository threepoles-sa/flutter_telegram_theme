import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/ui/widgets/invitation_content.dart';

@RoutePage()
class InvitationView extends StatelessWidget {
  const InvitationView({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: linearGradientDecoration(context),
    child: Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.share_app.tr()),
        leading: NavigationHelper.buildBackButton(context),
      ),
      body: const InvitationContent(),
    ),
  );
}
