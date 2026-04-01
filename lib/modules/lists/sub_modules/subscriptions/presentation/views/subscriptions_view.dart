import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscription_management_body.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscriptions_body.dart';

@RoutePage()
class SubscriptionsView extends StatelessWidget {
  const SubscriptionsView({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: linearGradientDecoration(context),
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          kIsWeb
              ? LocaleKeys.subscription_management.tr()
              : LocaleKeys.subscriptions_record.tr(),
        ),
        leading: NavigationHelper.buildBackButton(context),
      ),
      body: kIsWeb
          ? BlocProvider<SubscriptionManagementCubit>(
              create: (BuildContext context) => SubscriptionManagementCubit(),
              child: const SubscriptionManagementBody(),
            )
          : BlocProvider<SubscriptionsCubit>(
              create: (BuildContext context) => SubscriptionsCubit(),
              child: const SubscriptionsBody(),
            ),
    ),
  );
}
