import 'package:auto_route/auto_route.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:dynamic_page/helpers/dynamic_action_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/help_center/cubit/help_center_cubit.dart';
import 'package:salon_template/modules/lists/help_center/data_sources/local_help_center_data_source.dart';
import 'package:salon_template/modules/lists/help_center/data_sources/remote_help_center_data_source.dart';
import 'package:salon_template/modules/lists/help_center/repos/help_center_repository.dart';
import 'package:salon_template/widgets/loading_indicator.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class HelpCenterView extends StatefulWidget {
  const HelpCenterView({
    super.key,
    @QueryParam('title') this.title,
    @QueryParam('query') this.query,
  });
  final String? title;
  final String? query;

  @override
  State<HelpCenterView> createState() => _HelpCenterViewState();
}

class _HelpCenterViewState extends State<HelpCenterView> {
  late final DynamicActionHandler _actionHandler = DynamicActionHandler(
    context: context,
    config: DynamicActionConfig(
      onError: (String message) {
        if (mounted) {
          CustomSnackBar.error(context, message: message);
        }
      },
      onDeeplinkWithQuery: (String fullPath) =>
          context.router.pushPath(fullPath),
    ),
  );
  @override
  Widget build(BuildContext context) => Container(
        decoration: kLinearGradientDecoration,
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.title ?? LocaleKeys.help_center.tr()),
          ),
          body: BlocProvider<HelpCenterCubit>(
            create: (_) => HelpCenterCubit(
              repository: HelpCenterRepository(
                localDataSource: LocalHelpCenterDataSource(),
                remoteDataSource: RemoteHelpCenterDataSource(
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  userId: null,
                  salonId: null,
                ),
              ),
              query: widget.query,
            ),
            child: BlocBuilder<HelpCenterCubit, HelpCenterState>(
              builder: (BuildContext context, HelpCenterState state) => Center(
                child: ListView(
                  padding: kScaffoldPadding,
                  shrinkWrap:
                      state.status.isLoading || state.jsonWidgets.isEmpty,
                  children: state.status.isLoading
                      ? <Widget>[
                          const LoadingIndicator(),
                        ]
                      : state.status.isFailure
                          ? <Widget>[
                              Center(
                                child: Text(
                                  state.errorMessage ?? LocaleKeys.error.tr(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ]
                          : state.jsonWidgets.isEmpty
                              ? <Widget>[
                                  Center(
                                    child: Text(
                                      LocaleKeys.there_is_no_data.tr(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ]
                              : <Widget>[
                                  ...state.jsonWidgets.map(
                                    (WidgetData e) => e.build(
                                      onItemPressed:
                                          _actionHandler.handleAction,
                                    ),
                                  ),
                                ],
                ),
              ),
            ),
          ),
        ),
      );
}
