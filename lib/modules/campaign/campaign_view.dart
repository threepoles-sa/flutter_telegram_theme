import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/campaign/models/campaign_model.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

import 'cubit/campaign_cubit.dart';
import 'widgets/campaign_widgets.dart';

@RoutePage()
class CampaignView extends StatefulWidget {
  const CampaignView({super.key});

  @override
  State<CampaignView> createState() => _CampaignViewState();
}

class _CampaignViewState extends State<CampaignView> {
  Widget _buildStats() {
    // placeholder values for demonstration
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(LocaleKeys.campaign_duration.tr(namedArgs: <String, String>{'duration': '30'})),
        Text(LocaleKeys.campaign_time_left.tr(namedArgs: <String, String>{'time_left': '10'})),
        Text(LocaleKeys.campaign_visits_count.tr(namedArgs: <String, String>{'count': '1,234'})),
        Text(LocaleKeys.campaign_bookings_count.tr(namedArgs: <String, String>{'count': '567'})),
        Text(LocaleKeys.campaign_revenue_total.tr(namedArgs: <String, String>{'amount': '12,345'})),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CampaignCubit>(
      create: (_) => CampaignCubit()..loadCampaigns(),
      child: Builder(
        builder: (BuildContext context) => Scaffold(
          appBar: AppBar(title: Text(LocaleKeys.campaign_eid_title.tr())),
          body: BlocBuilder<CampaignCubit, CampaignState>(
            builder: (BuildContext context, CampaignState state) {
              switch (state.status) {
                case RequestStatus.loading:
                  return const Center(child: CircularProgressIndicator());
                case RequestStatus.failure:
                  return Center(
                    child: Text(state.errorMessage ?? LocaleKeys.error.tr()),
                  );
                case RequestStatus.success:
                  // show campaign overview above list
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          LocaleKeys.campaign_eid_title.tr(),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(LocaleKeys.campaign_eid_subtitle.tr()),
                        const SizedBox(height: 16),
                        Text(LocaleKeys.campaign_eid_description.tr()),
                        const SizedBox(height: 24),
                        _buildStats(),
                        const SizedBox(height: 24),
                        Text(
                          LocaleKeys.campaign_packages.tr(),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        ...state.campaigns
                            .map((Campaign c) => CampaignTile(title: c.name))
                            .toList(),
                      ],
                    ),
                  );
                default:
                  return const SizedBox.shrink();
              }
            },
          ),
        ),
      ),
    );
  }
}
