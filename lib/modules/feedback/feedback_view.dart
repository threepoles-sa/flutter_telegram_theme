import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
// ...existing code...
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/widgets/loading_indicator.dart';
import 'package:salon_template/modules/feedback/widgets/feedback_card.dart';

part 'tabs/features_tab.dart';
part 'tabs/issues_tab.dart';

@RoutePage()
class FeedbackView extends StatefulWidget {
  const FeedbackView({super.key});

  @override
  State<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<FeedbackView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AppServices appServices = GetIt.I.get<AppServices>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  TabBar _buildTabBar(int index, bool isRtl) => TabBar(
    isScrollable: false,
    controller: _tabController,
    indicatorSize: TabBarIndicatorSize.tab,
    splashFactory: NoSplash.splashFactory,
    overlayColor: WidgetStateProperty.all<Color>(kTransparent),
    labelStyle: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w400),
    unselectedLabelColor: kBlackColor900,
    indicatorColor: kBlackColor900,
    labelColor: kBlackColor,
    indicator: kContainerDecoration.copyWith(
      color: kPrimaryColor,
      borderRadius: isRtl
          ? BorderRadius.horizontal(
              left: index == 1 ? const Radius.circular(kRadius) : Radius.zero,
              right: index == 0 ? const Radius.circular(kRadius) : Radius.zero,
            )
          : BorderRadius.horizontal(
              left: index == 1 ? Radius.zero : const Radius.circular(kRadius),
              right: index == 0 ? Radius.zero : const Radius.circular(kRadius),
            ),
    ),
    dividerColor: kTransparent,
    tabs: const <Widget>[
      Tab(text: 'Features'), // TODO: Add to localization
      Tab(text: 'Issues'), // TODO: Add to localization
    ],
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = context.isRtl;
    final EdgeInsetsGeometry horizontalPadding = const EdgeInsets.symmetric(
      horizontal: 12,
    );

    return BlocProvider<FeedbackCubit>(
      create: (BuildContext context) {
        final FeedbackCubit cubit = FeedbackCubit(
          FeedbackRepository(
            baseUrl: 'http://192.168.1.100:89', // TODO: Move to config
            apiKey:
                '3BVAy7LzJv1g2zgLdZIZqT0oJPXc1YjGaVCkqOj4SDRS2fBM2R3JNRbJDbQYXkVZ', // TODO: Move to config
            // Pass user name and reference for auto-creation if needed
            impersonateUserName: appServices.user?.name,
            impersonateUserReference: appServices.user?.id != null
                ? 'user-${appServices.user!.id}'
                : null,
          ),
        );
        cubit.init();

        // Add listener to TabController to sync with cubit
        _tabController.animation!.addListener(() {
          if (_tabController.animation != null) {
            cubit.onTabChanged((_tabController.animation!.value).round());
          }
        });

        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Feedback'), // TODO: Add to localization
          bottom: PreferredSize(
            preferredSize: _buildTabBar(0, isRtl).preferredSize,
            child: BlocBuilder<FeedbackCubit, FeedbackState>(
              buildWhen: (FeedbackState previous, FeedbackState current) =>
                  previous.tabIndex != current.tabIndex,
              builder: (BuildContext context, FeedbackState state) => Container(
                margin: horizontalPadding,
                decoration: kContainerDecoration.copyWith(color: kWhiteColor),
                child: _buildTabBar(state.tabIndex, isRtl),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TabBarView(
            controller: _tabController,
            children: const <Widget>[
              // Features tab
              FeaturesTab(),
              // Issues tab
              IssuesTab(),
            ],
          ),
        ),
      ),
    );
  }
}
