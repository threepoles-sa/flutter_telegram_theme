import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/client_card.dart';
import 'package:salon_template/modules/client_management/cubit/client_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

class ClientManagementView extends StatefulWidget {
  final String? selectedClientId;

  const ClientManagementView({this.selectedClientId, super.key});

  @override
  State<ClientManagementView> createState() => _ClientManagementViewState();
}

class _ClientManagementViewState extends State<ClientManagementView> {
  final EasyRefreshController _refreshController = EasyRefreshController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientManagementCubit>().loadClients();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final String languageCode = context.languageCode;
    const TextStyle titleStyle = TextStyle(fontSize: 17);
    const TextStyle subtitleStyle = TextStyle(
      fontSize: 16,
      color: kDarkWhiteColor,
    );

    return BlocProvider<UserSettingsCubit>.value(
      value: GetIt.I<UserSettingsCubit>(),
      child: BlocSelector<UserSettingsCubit, UserSettingsState, UserPreferences>(
        selector: (UserSettingsState state) => state.userPreferences,
        builder: (BuildContext context, UserPreferences settings) {
          final UserPreferences userPreferences = settings;
          final String timeFormat = userPreferences.timeFormat;

          return Scaffold(
            body: BlocBuilder<ClientManagementCubit, ClientManagementState>(
              builder: (BuildContext context, ClientManagementState state) {
                final RequestStatus status = state.requestStatus;
                final QueryList<Client> queryClients = state.clients;
                final List<Client> allClients = queryClients.data;
                final List<Client> visibleClients = queryClients.data;
                const int _skeletonCount = 8;

                if (status == RequestStatus.failure && allClients.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(LocaleKeys.error_happened.tr()),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => context
                              .read<ClientManagementCubit>()
                              .loadClients(),
                          child: Text(LocaleKeys.retry.tr()),
                        ),
                      ],
                    ),
                  );
                }

                // When loading and no clients loaded yet, show skeletons in the
                // main list instead of returning an early placeholder.
                if (visibleClients.isEmpty && status != RequestStatus.loading) {
                  return Center(child: Text(LocaleKeys.there_is_no_data.tr()));
                }

                return EasyRefresh.builder(
                  controller: _refreshController,
                  refreshOnStart: false,
                  scrollController: _scrollController,
                  resetAfterRefresh: true,
                  callRefreshOverOffset: 80,
                  scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                      const BouncingScrollBehavior(),
                  onRefresh: () async {
                    final bool isSuccess = await context
                        .read<ClientManagementCubit>()
                        .loadClients();
                    return isSuccess
                        ? IndicatorResult.success
                        : IndicatorResult.fail;
                  },
                  onLoad: () async {
                    if (queryClients.isLastPage) {
                      return IndicatorResult.noMore;
                    }
                    final bool isSuccess = await context
                        .read<ClientManagementCubit>()
                        .loadMoreClients();
                    return isSuccess
                        ? IndicatorResult.success
                        : IndicatorResult.noMore;
                  },
                  header: ClassicHeader(
                    position: IndicatorPosition.locator,
                    showMessage: false,
                    safeArea: true,
                    clamping: false,
                    spacing: 0,
                    triggerOffset: 24,
                    textBuilder:
                        (
                          BuildContext context,
                          IndicatorState state,
                          String text,
                        ) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            text,
                            style: textTheme.titleMedium?.copyWith(
                              color: kDarkWhiteColor500,
                            ),
                          ),
                        ),
                    dragText: LocaleKeys.pull_to_refresh.tr(),
                    armedText: LocaleKeys.drop_to_refresh.tr(),
                    readyText: LocaleKeys.refreshing.tr(),
                    processingText: LocaleKeys.refreshing.tr(),
                    processedText: LocaleKeys.refreshed_successfully.tr(),
                    failedText: LocaleKeys.failed_refreshed.tr(),
                    noMoreText: LocaleKeys.no_more_data.tr(),
                    messageText: LocaleKeys.loading.tr(),
                  ),
                  footer: ClassicFooter(
                    position: IndicatorPosition.locator,
                    triggerOffset: 50,
                    messageBuilder:
                        (
                          BuildContext context,
                          IndicatorState state,
                          String? text,
                          DateTime? lastUpdated,
                        ) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                text ?? '',
                                style: textTheme.titleMedium?.copyWith(
                                  color: kDarkWhiteColor500,
                                ),
                              ),
                              if (lastUpdated != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: Text(
                                    '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTimeWithLatinDigits(timeFormat: timeFormat, languageCode: languageCode)}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: kGrayColor500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    textBuilder:
                        (
                          BuildContext context,
                          IndicatorState state,
                          String text,
                        ) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            text,
                            style: textTheme.titleMedium?.copyWith(
                              color: kDarkWhiteColor500,
                            ),
                          ),
                        ),
                    dragText: LocaleKeys.pull_to_refresh.tr(),
                    armedText: LocaleKeys.drop_to_refresh.tr(),
                    readyText: LocaleKeys.refreshing.tr(),
                    processingText: LocaleKeys.refreshing.tr(),
                    processedText: LocaleKeys.refreshed_successfully.tr(),
                    failedText: LocaleKeys.failed_refreshed.tr(),
                    noMoreText: LocaleKeys.no_more_data.tr(),
                    showMessage: false,
                  ),
                  childBuilder: (BuildContext context, ScrollPhysics physics) =>
                      CustomScrollView(
                        physics: physics,
                        controller: _scrollController,
                        slivers: <Widget>[
                          const HeaderLocator.sliver(),
                          const SliverGap(50),

                          SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (BuildContext context, int index) {
                                  // If loading and no clients are present yet, render
                                  // skeleton ClientCards inside the main list.
                                  if (status == RequestStatus.loading &&
                                      visibleClients.isEmpty) {
                                    return const Padding(
                                      padding: EdgeInsets.only(bottom: 12),
                                      child: ClientCard(isLoading: true),
                                    );
                                  }

                                  final Client client = visibleClients[index];
                                  final bool isSelected =
                                      client.id == widget.selectedClientId;

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: ClientCard(
                                      client: client,
                                      selected: isSelected,
                                      titleStyle: titleStyle,
                                      subtitleStyle: subtitleStyle,
                                      onTap: () {
                                        // Optional navigation hook
                                        // if (client.id != null) {
                                        //   context.router.push(ClientDetailsRoute(id: client.id!));
                                        // }
                                      },
                                    ),
                                  );
                                },
                                childCount:
                                    (status == RequestStatus.loading &&
                                        visibleClients.isEmpty)
                                    ? _skeletonCount
                                    : visibleClients.length,
                              ),
                            ),
                          ),

                          const FooterLocator.sliver(clearExtent: false),
                        ],
                      ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
