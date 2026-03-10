import 'dart:async';
import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/models/fider/fider_user.dart';
import 'package:salon_template/data/models/fider/fider_view_option.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/widgets/feedback_card.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';

@RoutePage()
class FeedbackView extends StatefulWidget {
  const FeedbackView({super.key});

  @override
  State<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<FeedbackView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final EasyRefreshController _easyRefreshController = EasyRefreshController();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  late final FeedbackRepository feedbackRepository;

  void refreshPosts() => _easyRefreshController.callRefresh(
    // overOffset: 100,
    scrollController: _scrollController,
    force: true,
  );

  @override
  void initState() {
    super.initState();
    final String fiderConfigRaw = FirebaseRemoteConfig.instance.getString(
      RemoteConfigKeys.fiderConfig,
    );

    String? fiderBaseUrl;
    String? fiderApiKey;

    try {
      final dynamic decoded = json.decode(fiderConfigRaw);
      if (decoded is Map<String, dynamic>) {
        if (flavor.isProduction) {
          if (decoded.containsKey('fider_url') &&
              decoded['fider_url'] is String) {
            final String value = decoded['fider_url'] as String;
            if (value.isNotEmpty) fiderBaseUrl = value;
          }
          if (decoded.containsKey('key') && decoded['key'] is String) {
            final String value = decoded['key'] as String;
            if (value.isNotEmpty) fiderApiKey = value;
          }
        } else {
          if (decoded.containsKey('fider_url_dev') &&
              decoded['fider_url_dev'] is String) {
            final String value = decoded['fider_url_dev'] as String;
            if (value.isNotEmpty) fiderBaseUrl = value;
          }
          if (decoded.containsKey('key_dev') && decoded['key_dev'] is String) {
            final String value = decoded['key_dev'] as String;
            if (value.isNotEmpty) fiderApiKey = value;
          }
        }
      }
    } catch (e) {
      // ignore errors
    }

    feedbackRepository = FeedbackRepository(
      baseUrl: fiderBaseUrl ?? Env.feedbackApiUrl,
      apiKey: fiderApiKey ?? Env.feedbackApiKey,
      impersonateUserName: appServices.user?.name,
      impersonateUserReference: appServices.user?.id != null
          ? 'user-${appServices.user!.id}'
          : null,
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Shows a bottom sheet allowing the user to pick a single tag. Returns the
  /// selected tag slug or null if cleared/cancelled.
  Future<void> _showTagSelectionSheet(
    BuildContext context,
    FeedbackState state,
    Function(String? result) onSelected,
  ) async {
    final AppColors appColors = context.appColors;
    String? localSelected = state.selectedTagSlugs.isNotEmpty
        ? state.selectedTagSlugs.first
        : null;

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.filter_by_tags.tr(),
      height: 520,
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext sheetCtx, StateSetter setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 20),
                itemCount: state.tags.length + 1,
                itemBuilder: (_, int idx) {
                  if (idx == 0) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: localSelected == null
                              ? appColors.primary
                              : appColors.pinCellBackground,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: RadioListTile<String?>(
                        tileColor: AppPalette.transparent,
                        value: null,
                        groupValue: localSelected,
                        title: Text(LocaleKeys.all_posts.tr()),
                        onChanged: (String? v) {
                          setState(() {
                            localSelected = v;
                          });
                        },
                      ),
                    );
                  }

                  final int tagIndex = idx - 1;
                  final FiderTag tag = state.tags[tagIndex];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: localSelected == tag.slug
                            ? appColors.primary
                            : appColors.pinCellBackground,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: RadioListTile<String?>(
                      value: tag.slug,
                      groupValue: localSelected,
                      title: Text(
                        AppStrings.translateFeedbackTag(
                          tag.slug,
                          context.locale.languageCode,
                        ),
                      ),
                      onChanged: (String? v) {
                        setState(() {
                          localSelected = v;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: 4,
                    child: IndicatorButton(
                      isLoading: false,
                      onPressed: () {
                        // Call the callback instead of popping with result to avoid
                        onSelected(localSelected);
                        Navigator.of(sheetContext).maybePop();
                      },
                      text: LocaleKeys.confirm.tr(),
                    ),
                  ),

                  kHorizontalSpace,

                  // Reset button
                  Expanded(
                    flex: 2,
                    child: IndicatorButton(
                      isLoading: false,
                      outlined: true,
                      onPressed: () {
                        // Navigator.of(sheetContext).pop(null);
                        setState(() {
                          localSelected = null;
                        });
                      },
                      text: LocaleKeys.reset.tr(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final AppColors appColors = context.appColors;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.suggestions_and_complaints.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: BlocProvider<FeedbackCubit>(
          create: (BuildContext context) =>
              FeedbackCubit(feedbackRepository)..init(),
          child: BlocBuilder<FeedbackCubit, FeedbackState>(
            builder: (BuildContext context, FeedbackState state) {
              final bool isLoading =
                  state.requestStatus == RequestStatus.loading;
              final bool hasFilters =
                  state.selectedTagSlugs.isNotEmpty ||
                  state.searchQuery.isNotEmpty ||
                  (state.viewOption != FiderViewOption.mostWanted);

              return Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder:
                          (
                            BuildContext context,
                            TextEditingValue value,
                            _,
                          ) => Row(
                            children: <Widget>[
                              Expanded(
                                child: BorderlessTextField(
                                  controller: _searchController,
                                  labelWidget: Text(
                                    LocaleKeys.search_placeholder.tr(),
                                  ),
                                  prefixWidget: const Padding(
                                    padding: EdgeInsetsDirectional.only(end: 8),
                                    child: Icon(Icons.search, size: 20),
                                  ),
                                  suffixWidget: value.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            final String currentSearch = context
                                                .read<FeedbackCubit>()
                                                .state
                                                .searchQuery;
                                            _searchController.clear();

                                            if (currentSearch.isNotEmpty) {
                                              context
                                                  .read<FeedbackCubit>()
                                                  .updateSearchQuery('');
                                            }
                                          },
                                        )
                                      : null,
                                  onChanged: (String value) {
                                    _debounceTimer?.cancel();
                                    _debounceTimer = Timer(
                                      const Duration(milliseconds: 500),
                                      () {
                                        context
                                            .read<FeedbackCubit>()
                                            .updateSearchQuery(value.trim());
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                    ),
                  ),

                  // Order filter is now included in the horizontal tags list
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AnimatedSlidingSwitcher(
                        key: const ValueKey<String>('clear_all_filters'),
                        duration: kAnimationDuration,
                        slideDirection: context.isRtl
                            ? AxisDirection.left
                            : AxisDirection.right,
                        child: hasFilters
                            ? Container(
                                key: const ValueKey<bool>(true),
                                padding: const EdgeInsets.all(8),
                                margin: const EdgeInsetsDirectional.only(
                                  start: 8,
                                ),
                                decoration: containerDecoration(context)
                                    .copyWith(
                                      color: appColors.surface,
                                      border: Border.all(
                                        color: appColors.outline,
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                child: GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    context
                                        .read<FeedbackCubit>()
                                        .clearFilters();
                                    // trigger reload via EasyRefresh controller
                                    refreshPosts();
                                  },
                                  child: Text(
                                    LocaleKeys.clear_all.tr(),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: appColors.error,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(key: ValueKey<bool>(false)),
                      ),
                      // Single-select tag filter shown as a FilterBox that opens a
                      // bottom sheet with radio options (similar to order sheet).
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            spacing: 10,
                            children: <Widget>[
                              // Order filter (first)
                              FilterBox(
                                title: _localizeFiderOption(state.viewOption),
                                isEnabled: true,
                                minimal: false,
                                onTap: () => _showOrderBottomSheet(
                                  context,
                                  state,
                                  (FiderViewOption? selected) {
                                    // apply selection in the cubit and refresh
                                    context
                                        .read<FeedbackCubit>()
                                        .updateViewOption(selected);
                                    refreshPosts();
                                  },
                                ),
                              ),

                              // Tag selector as a single FilterBox
                              FilterBox(
                                title: state.selectedTagSlugs.isNotEmpty
                                    ? AppStrings.translateFeedbackTag(
                                        state.selectedTagSlugs.first,
                                        context.locale.languageCode,
                                      )
                                    : LocaleKeys.filter_by_tags.tr(),
                                // appliedFiltersCount:
                                //     state.selectedTagSlugs.isNotEmpty ? 1 : 0,
                                isEnabled: state.tags.isNotEmpty,
                                onTap: () async {
                                  final FeedbackCubit cubit = context
                                      .read<FeedbackCubit>();
                                  await _showTagSelectionSheet(context, state, (
                                    String? result,
                                  ) {
                                    // update cubit with single selection
                                    cubit.selectSingleTag(result);
                                    // trigger refresh
                                    refreshPosts();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  kGap10,

                  Expanded(
                    child: EasyRefresh.builder(
                      controller: _easyRefreshController,
                      refreshOnStart: false,
                      resetAfterRefresh: true,
                      // callRefreshOverOffset: 100,
                      scrollController: _scrollController,
                      scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                          const BouncingScrollBehavior(),
                      onRefresh: () async {
                        final bool ok = await context
                            .read<FeedbackCubit>()
                            .refresh();
                        return ok
                            ? IndicatorResult.success
                            : IndicatorResult.fail;
                      },
                      // onLoad: () async {
                      //   // Attempt to load more posts in background (Fider API returns all posts)
                      //   await context
                      //       .read<FeedbackCubit>()
                      //       .refreshInBackground();

                      //   final bool success =
                      //       context.read<FeedbackCubit>().state.requestStatus ==
                      //       RequestStatus.success;

                      //   // If success, signal success; otherwise signal no more data/failure
                      //   return success
                      //       ? IndicatorResult.success
                      //       : IndicatorResult.noMore;
                      // },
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                text,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: appColors.onSurfaceHint),
                              ),
                            ),
                        dragText: LocaleKeys.pull_to_refresh.tr(),
                        armedText: LocaleKeys.drop_to_refresh.tr(),
                        readyText: LocaleKeys.refreshing.tr(),
                        processingText: LocaleKeys.refreshing.tr(),
                        processedText: LocaleKeys.refreshed_successfully.tr(),
                        failedText: LocaleKeys.failed_refreshed.tr(),
                      ),
                      childBuilder:
                          (BuildContext context, ScrollPhysics physics) =>
                              CustomScrollView(
                                physics: physics,
                                controller: _scrollController,
                                slivers: <Widget>[
                                  const HeaderLocator.sliver(
                                    clearExtent: false,
                                  ),
                                  SliverPadding(
                                    padding: const EdgeInsets.all(0.0),
                                    sliver: isLoading && state.posts.isEmpty
                                        ? _buildShimmerGrid()
                                        : state.posts.isEmpty
                                        ? _buildEmptyState(context)
                                        : _buildPostsGrid(
                                            context.read<FeedbackCubit>(),
                                          ),
                                  ),
                                ],
                              ),
                    ),
                  ),
                  kGap10,

                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      child: IndicatorButton(
                        onPressed: () {
                          context.appRouter.push(
                            CreatePostRoute(
                              feedbackCubit: context.read<FeedbackCubit>(),
                              feedbackRepository: feedbackRepository,
                            ),
                          );
                        },
                        isLoading: false,
                        text: LocaleKeys.create_post.tr(),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() => SliverToBoxAdapter(
    child: ResponsiveGridList(
      listViewBuilderOptions: kStaticListViewOptionsRGL,
      minItemWidth: kMinItemWidthRGL,
      maxItemsPerRow: kMaxItemsPerRowRGL,
      horizontalGridMargin: kHorizontalGridSpacingRGL,
      verticalGridMargin: kVerticalGridMargin,
      horizontalGridSpacing: kHorizontalGridSpacingRGL,
      verticalGridSpacing: kVerticalGridSpacingRGL,
      children: List<Widget>.generate(
        6,
        (_) => FeedbackCard(post: _dummyPost, isShimmering: true),
      ),
    ),
  );

  Widget _buildEmptyState(BuildContext context) => SliverFillRemaining(
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.feedback_outlined,
            size: 80,
            color: Theme.of(context).disabledColor,
          ),
          const SizedBox(height: 16.0),
          Text(
            LocaleKeys.no_feedback.tr(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8.0),
          Text(
            LocaleKeys.no_feedback_hint.tr(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );

  Widget _buildPostsGrid(FeedbackCubit cubit) => SliverToBoxAdapter(
    child: ResponsiveGridList(
      listViewBuilderOptions: kStaticListViewOptionsRGL,
      minItemWidth: kMinItemWidthRGL,
      maxItemsPerRow: kMaxItemsPerRowRGL,
      horizontalGridMargin: kHorizontalGridSpacingRGL,
      verticalGridMargin: kVerticalGridMargin,
      horizontalGridSpacing: kHorizontalGridSpacingRGL,
      verticalGridSpacing: kVerticalGridSpacingRGL,
      children: cubit.state.posts
          .map(
            (FiderPost post) => FeedbackCard(
              post: post,
              isShimmering: false,
              onTap: () => context.appRouter.push(
                PostDetailsRoute(
                  post: post,
                  feedbackRepository: feedbackRepository,
                  feedbackCubit: cubit,
                  onPostUpdated: () => cubit.refresh(),
                ),
              ),
            ),
          )
          .toList(),
    ),
  );

  Future<void> _showOrderBottomSheet(
    BuildContext context,
    FeedbackState state,
    Function(FiderViewOption? result) onSelected,
  ) async {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final AppColors appColors = context.appColors;
    FiderViewOption? localSelectedView = state.viewOption;

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.order.tr(),
      height: 550,
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext statefulContext, StateSetter setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              LocaleKeys.order_posts_by.tr(),
              style: textTheme.titleMedium?.copyWith(
                color: appColors.onSurfaceHint,
              ),
            ),
            kVerticalSpace,

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                physics: const BouncingScrollPhysics(),
                children: <Widget>[
                  // Most Wanted
                  _buildOrderOption(
                    localSelectedView,
                    FiderViewOption.mostWanted,
                    (FiderViewOption? value) {
                      setState(() {
                        localSelectedView = value;
                      });
                    },
                  ),

                  // Recent
                  _buildOrderOption(localSelectedView, FiderViewOption.recent, (
                    FiderViewOption? value,
                  ) {
                    setState(() {
                      localSelectedView = value;
                    });
                  }),

                  // My Votes
                  _buildOrderOption(
                    localSelectedView,
                    FiderViewOption.myVotes,
                    (FiderViewOption? value) {
                      setState(() {
                        localSelectedView = value;
                      });
                    },
                  ),

                  // Most Discussed
                  _buildOrderOption(
                    localSelectedView,
                    FiderViewOption.mostDiscussed,
                    (FiderViewOption? value) {
                      setState(() {
                        localSelectedView = value;
                      });
                    },
                  ),

                  // Trending
                  _buildOrderOption(
                    localSelectedView,
                    FiderViewOption.trending,
                    (FiderViewOption? value) {
                      setState(() {
                        localSelectedView = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Row(
                children: <Widget>[
                  // Apply button
                  Expanded(
                    flex: 4,
                    child: IndicatorButton(
                      isLoading: false,
                      onPressed: () {
                        // Use the callback so caller can decide how to apply
                        onSelected(localSelectedView);
                        // close the sheet
                        Navigator.of(sheetContext).maybePop();
                      },
                      text: LocaleKeys.show_results.tr(),
                    ),
                  ),
                  kHorizontalSpace,

                  // Reset button
                  Expanded(
                    flex: 2,
                    child: IndicatorButton(
                      isLoading: false,
                      outlined: true,
                      onPressed: () => setState(
                        () => localSelectedView = FiderViewOption.mostWanted,
                      ),
                      text: LocaleKeys.reset.tr(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderOption(
    FiderViewOption? selectedView,
    FiderViewOption option,
    void Function(FiderViewOption?) onChanged,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      border: Border.all(
        color: selectedView == option
            ? context.appColors.primary
            : context.appColors.pinCellBackground,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    child: RadioListTile<FiderViewOption?>(
      tileColor: AppPalette.transparent,
      value: option,
      groupValue: selectedView,
      title: Text(_localizeFiderOption(option)),
      onChanged: onChanged,
    ),
  );

  String _localizeFiderOption(FiderViewOption option) {
    switch (option) {
      case FiderViewOption.all:
        return LocaleKeys.order_posts_all.tr();
      case FiderViewOption.recent:
        return LocaleKeys.order_posts_recent.tr();
      case FiderViewOption.myVotes:
        return LocaleKeys.order_posts_my_votes.tr();
      case FiderViewOption.mostWanted:
        return LocaleKeys.order_posts_most_wanted.tr();
      case FiderViewOption.mostDiscussed:
        return LocaleKeys.order_posts_most_discussed.tr();
      case FiderViewOption.trending:
        return LocaleKeys.order_posts_trending.tr();
      case FiderViewOption.planned:
        return LocaleKeys.order_posts_planned.tr();
      case FiderViewOption.started:
        return LocaleKeys.order_posts_started.tr();
      case FiderViewOption.completed:
        return LocaleKeys.order_posts_completed.tr();
      case FiderViewOption.declined:
        return LocaleKeys.order_posts_declined.tr();
    }
  }

  static final FiderPost _dummyPost = FiderPost(
    id: 0,
    number: 0,
    title: 'Loading placeholder title',
    slug: 'placeholder',
    description: 'This is a placeholder description for the loading state',
    createdAt: DateTime.now(),
    status: 'open',
    user: const FiderUser(
      id: 0,
      name: 'User Name',
      email: null,
      role: 'visitor',
    ),
    hasVoted: false,
    votesCount: 0,
    commentsCount: 0,
    tags: const <String>[],
  );
}
