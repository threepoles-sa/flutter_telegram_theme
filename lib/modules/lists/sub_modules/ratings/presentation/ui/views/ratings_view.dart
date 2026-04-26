import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/cubit/ratings_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/cubit/ratings_state.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/presentation/ui/widgets/ratings_tab_content.dart';
import 'package:salon_template/widgets/underline_tab.dart';

@RoutePage()
class RatingsView extends StatefulWidget {
  const RatingsView({super.key});

  @override
  State<RatingsView> createState() => _RatingsViewState();
}

class _RatingsViewState extends State<RatingsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: linearGradientDecoration(context),
        child: BlocProvider<RatingsCubit>(
          create: (BuildContext context) => RatingsCubit()..init(),
          child: Scaffold(
            appBar: AppBar(
              title: Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(LocaleKeys.ratings.tr()),
              ),
              leading: NavigationHelper.buildBackButton(context),
              bottom: UnderlineTabs(
                controller: _tabController,
                fillWidth: true,
                backgroundColor: kTransparent,
                slim: true,
                tabs: <String>[
                  LocaleKeys.salon_ratings,
                  LocaleKeys.specialist_ratings,
                  LocaleKeys.service_ratings,
                ],
              ),
            ),
            body: BlocBuilder<RatingsCubit, RatingsState>(
              builder: (BuildContext context, RatingsState state) => TabBarView(
                controller: _tabController,
                children: <Widget>[
                  RatingsTabContent(
                    ratings: state.salonRatings,
                    status: state.status,
                    type: RatingTabType.salon,
                  ),
                  RatingsTabContent(
                    ratings: state.specialistRatings,
                    status: state.status,
                    type: RatingTabType.specialists,
                  ),
                  RatingsTabContent(
                    ratings: state.serviceRatings,
                    status: state.status,
                    type: RatingTabType.services,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
