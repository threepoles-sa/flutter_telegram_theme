part of '../feedback_view.dart';

class FeaturesTab extends StatefulWidget {
  const FeaturesTab({super.key});

  @override
  State<FeaturesTab> createState() => _FeaturesTabState();
}

class _FeaturesTabState extends State<FeaturesTab>
    with AutomaticKeepAliveClientMixin {
  late final EasyRefreshController easyRefreshController =
      EasyRefreshController();
  late final ScrollController scrollController = ScrollController();
  final UserPreferences userSettingsCubit =
      GetIt.I<UserSettingsCubit>().state.userPreferences;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Initial load handled by cubit.init() in parent
    });
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return BlocBuilder<FeedbackCubit, FeedbackState>(
      builder: (BuildContext context, FeedbackState state) {
        final QueryList<AstutoPost> posts = state.featurePosts;

        if (state.requestStatus == RequestStatus.loading &&
            posts.data.isEmpty) {
          return const Center(child: LoadingIndicator());
        }

        if (state.requestStatus == RequestStatus.failure &&
            posts.data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(LocaleKeys.error.tr(), style: textTheme.titleLarge),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.read<FeedbackCubit>().refresh(
                    FeedbackTab.features,
                  ),
                  child: Text(LocaleKeys.retry.tr()),
                ),
              ],
            ),
          );
        }

        if (posts.data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.lightbulb_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'No features yet', // TODO: Add to localization
                  style: textTheme.titleMedium?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return EasyRefresh.builder(
          controller: easyRefreshController,
          scrollController: scrollController,
          onRefresh: () async => context
              .read<FeedbackCubit>()
              .refresh(FeedbackTab.features)
              .then((String? value) {
                if (value != null) {
                  if (context.mounted) {
                    context.showErrorSnackBar(message: value);
                  }
                  return IndicatorResult.fail;
                } else {
                  return IndicatorResult.success;
                }
              }),
          onLoad: () async {
            if (!posts.isLastPage) {
              await context.read<FeedbackCubit>().loadMore(
                FeedbackTab.features,
              );
            }
            return posts.isLastPage
                ? IndicatorResult.noMore
                : IndicatorResult.success;
          },
          header: ClassicHeader(
            position: IndicatorPosition.locator,
            showMessage: false,
            safeArea: true,
            clamping: false,
            spacing: 0,
            triggerOffset: 24,
            textBuilder:
                (BuildContext context, IndicatorState state, String text) =>
                    Padding(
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
                            '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTime(timeFormat: userSettingsCubit.timeFormat)}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: kGrayColor500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
          ),
          childBuilder: (BuildContext context, ScrollPhysics physics) =>
              ListView.separated(
                controller: scrollController,
                physics: physics,
                padding: const EdgeInsets.all(16),
                itemCount: posts.data.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(height: 12),
                itemBuilder: (BuildContext context, int index) {
                  final AstutoPost post = posts.data[index];
                  return FeedbackCard(
                    post: post,
                    onTap: () {
                      // TODO: Navigate to post details
                    },
                  );
                },
              ),
        );
      },
    );
  }

  @override
  void dispose() {
    easyRefreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
