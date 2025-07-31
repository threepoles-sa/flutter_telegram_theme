import 'package:auto_route/auto_route.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:dynamic_page/helpers/dynamic_action_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/terms_conditions/cubit/terms_conditions_cubit.dart';
import 'package:salon_template/modules/terms_conditions/data_sources/local_terms_data_source.dart';
import 'package:salon_template/modules/terms_conditions/data_sources/remote_terms_data_source.dart';
import 'package:salon_template/modules/terms_conditions/repos/terms_repository.dart';
import 'package:salon_template/widgets/loading_indicator.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class TermsAndConditionsView extends StatefulWidget {
  const TermsAndConditionsView({super.key});

  @override
  State<TermsAndConditionsView> createState() => _TermsAndConditionsViewState();
}

class _TermsAndConditionsViewState extends State<TermsAndConditionsView> {
  late final DynamicActionHandler _actionHandler = DynamicActionHandler(
    context: context,
    config: DynamicActionConfig(
      onError: (String message) {
        if (mounted) {
          CustomSnackBar.error(context, message: message);
        }
      },
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
        decoration: kLinearGradientDecoration,
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.terms_and_conditions.tr()),
          ),
          body: BlocProvider<TermsConditionsCubit>(
            create: (_) => TermsConditionsCubit(
              repository: TermsRepository(
                localDataSource: LocalTermsDataSource(),
                remoteDataSource: RemoteTermsDataSource(
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  userId: null,
                  salonId: null,
                ),
              ),
            ),
            child: BlocBuilder<TermsConditionsCubit, TermsConditionsState>(
              builder: (BuildContext context, TermsConditionsState state) =>
                  SafeArea(
                child: state.status.isLoading
                    ? const Center(child: LoadingIndicator())
                    : state.status.isFailure
                        ? Center(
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
                        : state.jsonWidgets.isEmpty
                            ? Center(
                                child: Text(
                                  LocaleKeys.there_is_no_data.tr(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  // Main content
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: SingleChildScrollView(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: state.jsonWidgets
                                                .where(
                                                  (WidgetData widget) =>
                                                      widget.type != 'button',
                                                )
                                                .map(
                                                  (WidgetData e) => e.build(
                                                    onItemPressed:
                                                        _actionHandler
                                                            .handleAction,
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Action button at the bottom (if exists)
                                  ...state.jsonWidgets
                                      .where(
                                        (WidgetData widget) =>
                                            widget.type == 'button',
                                      )
                                      .map(
                                        (WidgetData e) => Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            16.0,
                                            0,
                                            16.0,
                                            16.0,
                                          ),
                                          child: e.build(
                                            onItemPressed:
                                                _actionHandler.handleAction,
                                          ),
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
