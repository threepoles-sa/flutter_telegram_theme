import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
// env import removed (unused)
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/models/fider/fider_user.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/widgets/feedback_card.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';

@RoutePage()
class FeedbackView extends StatefulWidget {
  const FeedbackView({super.key});

  @override
  State<FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<FeedbackView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late final FeedbackRepository feedbackRepository = FeedbackRepository(
    baseUrl: Env.feedbackApiUrl,
    apiKey: Env.feedbackApiKey,
    impersonateUserName: appServices.user?.name,
    impersonateUserReference: appServices.user?.id != null
        ? 'user-${appServices.user!.id}'
        : null,
  );

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.suggestions_and_complaints.tr())),
        body: BlocProvider<FeedbackCubit>(
          create: (BuildContext context) =>
              FeedbackCubit(feedbackRepository)..init(),
          child: BlocBuilder<FeedbackCubit, FeedbackState>(
            builder: (BuildContext context, FeedbackState state) {
              final bool isLoading =
                  state.requestStatus == RequestStatus.loading;
              final bool hasFilters =
                  state.selectedTagSlugs.isNotEmpty ||
                  state.searchQuery.isNotEmpty;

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
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed:
                                    value.text.trim().isEmpty || isLoading
                                    ? null
                                    : () {
                                        context
                                            .read<FeedbackCubit>()
                                            .updateSearchQuery(
                                              value.text.trim(),
                                            );
                                      },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                icon: Icon(
                                  Icons.search,
                                  color: value.text.trim().isEmpty || isLoading
                                      ? theme.disabledColor
                                      : kDarkGreenColor,
                                ),
                                label: Text(
                                  LocaleKeys.search.tr(),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color:
                                        value.text.trim().isEmpty || isLoading
                                        ? theme.disabledColor
                                        : kDarkGreenColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                    ),
                  ),

                  if (state.tags.isNotEmpty)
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 10,
                                  ),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  decoration: kContainerDecoration.copyWith(
                                    color: kWhiteColor,
                                    border: Border.all(
                                      color: kWhiteColor200,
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
                                    },
                                    child: Text(
                                      LocaleKeys.clear_all.tr(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: kRedColor,
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey<bool>(false),
                                ),
                        ),
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: state.tags.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8.0),
                              itemBuilder: (BuildContext context, int index) {
                                final FiderTag tag = state.tags[index];
                                final bool isSelected = state.selectedTagSlugs
                                    .contains(tag.slug);
                                final String languageCode =
                                    context.locale.languageCode;

                                return FilterBox(
                                  title: AppStrings.translateFeedbackTag(
                                    tag.slug,
                                    languageCode,
                                  ),
                                  appliedFiltersCount: isSelected ? 1 : 0,
                                  minimal: true,
                                  onTap: () => context
                                      .read<FeedbackCubit>()
                                      .toggleTagFilter(tag.slug),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                  kGap10,

                  Expanded(
                    child: EasyRefresh.builder(
                      refreshOnStart: true,
                      scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                          const ScrollBehavior(),
                      scrollController: _scrollController,
                      onRefresh: () async {
                        final bool ok = await context
                            .read<FeedbackCubit>()
                            .refresh();
                        return ok
                            ? IndicatorResult.success
                            : IndicatorResult.fail;
                      },
                      header: ClassicHeader(
                        position: IndicatorPosition.locator,
                        showMessage: false,
                        safeArea: true,
                        clamping: true,
                        spacing: 0,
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
                                    ?.copyWith(color: kDarkWhiteColor500),
                              ),
                            ),
                        dragText: LocaleKeys.pull_to_refresh.tr(),
                        armedText: LocaleKeys.drop_to_refresh.tr(),
                        readyText: LocaleKeys.refreshing.tr(),
                        processingText: LocaleKeys.refreshing.tr(),
                        processedText: LocaleKeys.refreshed_successfully.tr(),
                      ),
                      childBuilder:
                          (BuildContext context, ScrollPhysics physics) =>
                              NestedScrollView(
                                physics: physics,
                                headerSliverBuilder:
                                    (
                                      BuildContext context,
                                      bool innerBoxIsScrolled,
                                    ) => <Widget>[
                                      const HeaderLocator.sliver(
                                        clearExtent: false,
                                      ),
                                    ],
                                body: CustomScrollView(
                                  physics: physics,
                                  controller: _scrollController,
                                  slivers: <Widget>[
                                    SliverPadding(
                                      padding: const EdgeInsets.all(0.0),
                                      sliver: isLoading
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
