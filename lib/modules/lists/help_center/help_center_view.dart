import 'package:auto_route/auto_route.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/help_center/cubit/help_center_cubit.dart';
import 'package:salon_template/modules/lists/help_center/data_sources/local_help_center_data_source.dart';
import 'package:salon_template/modules/lists/help_center/data_sources/remote_help_center_data_source.dart';
import 'package:salon_template/modules/lists/help_center/repos/help_center_repository.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/loading_indicator.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class HelpCenterView extends StatefulWidget {
  const HelpCenterView({super.key, this.title, this.query});
  final String? title;
  final String? query;

  @override
  State<HelpCenterView> createState() => _HelpCenterViewState();
}

class _HelpCenterViewState extends State<HelpCenterView> {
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
                remoteDataSource: RemoteHelpCenterDataSource(),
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
                              )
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
                                          (Map<String, dynamic>? data) =>
                                              _handleWidgetAction(data),
                                    ),
                                  ),
                                ],
                ),
              ),
            ),
          ),
        ),
      );

  void _handleWidgetAction(Map<String, dynamic>? data) {
    if (data == null) return;

    final String? action = data['action'] as String?;
    final String? path = data['path'] as String?;
    final String? query = data['query'] as String?;
    final String title = data['title'] as String? ?? 'المحتوى';

    switch (action) {
      case 'url':
        if (path != null) {
          _launchExternalUrl(path);
        }
        break;
      case 'deeplink':
        if (path != null && query != null) {
          _navigateToHelpCenter(title, query);
        }
        break;
      default:
        // Handle unknown action types or log them if needed
        break;
    }
  }

  Future<void> _launchExternalUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showError('لا يمكن فتح الرابط');
      }
    } catch (error) {
      _showError(error.toString());
    }
  }

  void _navigateToHelpCenter(String title, String query) {
    context.pushRoute(
      HelpCenterRoute(
        title: title,
        query: query,
      ),
    );
  }

  void _showError(String message) {
    if (mounted) {
      CustomSnackBar.error(context, message: message);
    }
  }
}
