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
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/suppliers/cubit/supplier_management_cubit.dart';
import 'package:salon_template/widgets/supplier_card.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

class SupplierManagementView extends StatefulWidget {
  const SupplierManagementView({super.key});

  @override
  State<SupplierManagementView> createState() => _SupplierManagementViewState();
}

class _SupplierManagementViewState extends State<SupplierManagementView> {
  final EasyRefreshController _refreshController = EasyRefreshController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierManagementCubit>().init();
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

    return BlocProvider<UserSettingsCubit>.value(
      value: GetIt.I<UserSettingsCubit>(),
      child: BlocSelector<UserSettingsCubit, UserSettingsState, UserPreferences>(
        selector: (UserSettingsState state) => state.userPreferences,
        builder: (BuildContext context, UserPreferences settings) {
          final String timeFormat = settings.timeFormat;

          return Scaffold(
            body: BlocBuilder<SupplierManagementCubit, SupplierManagementState>(
              builder: (BuildContext context, SupplierManagementState state) {
                final RequestStatus status = state.requestStatus;
                final QueryList<Supplier> suppliersQuery = state.suppliers;
                final List<Supplier> suppliers = suppliersQuery.data;

                if (status == RequestStatus.failure && suppliers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          state.errorMessage ?? LocaleKeys.error_happened.tr(),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => context
                              .read<SupplierManagementCubit>()
                              .refreshSuppliers(),
                          child: Text(LocaleKeys.retry.tr()),
                        ),
                      ],
                    ),
                  );
                }

                if (suppliers.isEmpty && status != RequestStatus.loading) {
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
                    final result = await context
                        .read<SupplierManagementCubit>()
                        .refreshSuppliers();
                    return result.fold(
                      (String message) => IndicatorResult.fail,
                      (_) => IndicatorResult.success,
                    );
                  },
                  onLoad: () async {
                    if (suppliersQuery.isLastPage || state.isLoadingMore) {
                      return IndicatorResult.noMore;
                    }
                    final result = await context
                        .read<SupplierManagementCubit>()
                        .loadSuppliers();
                    return result.fold(
                      (String message) => IndicatorResult.fail,
                      (_) => IndicatorResult.success,
                    );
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
                          const SliverGap(20),

                          SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (BuildContext context, int index) {
                                  if (status == RequestStatus.loading &&
                                      suppliers.isEmpty) {
                                    return const Padding(
                                      padding: EdgeInsets.only(bottom: 12),
                                      child: SupplierCard(isLoading: true),
                                    );
                                  }

                                  final Supplier supplier = suppliers[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: SupplierCard(supplier: supplier),
                                  );
                                },
                                childCount:
                                    status == RequestStatus.loading &&
                                        suppliers.isEmpty
                                    ? 10
                                    : suppliers.isEmpty
                                    ? 1
                                    : suppliers.length,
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
