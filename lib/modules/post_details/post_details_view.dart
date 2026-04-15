import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/fider/fider_comment.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/models/fider/fider_user.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/widgets/comment_card.dart';
import 'package:salon_template/modules/feedback/widgets/like_button.dart';
import 'package:salon_template/modules/post_details/cubit/post_details_cubit.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';

@RoutePage()
class PostDetailsView extends StatelessWidget {
  final Function()? onPostUpdated;
  final FeedbackRepository? feedbackRepository;
  final FeedbackCubit? feedbackCubit;

  const PostDetailsView({
    required this.post,
    this.onPostUpdated,
    this.feedbackRepository,
    this.feedbackCubit,
    super.key,
  });

  final FiderPost post;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <BlocProvider<dynamic>>[
      BlocProvider<PostDetailsCubit>(
        create: (BuildContext ctx) => PostDetailsCubit(
          feedbackRepository ??
              FeedbackRepository(
                baseUrl: Env.feedbackApiUrl,
                apiKey: Env.feedbackApiKey,
              ),
          post,
        )..loadComments(),
      ),
      (feedbackCubit != null)
          ? BlocProvider<FeedbackCubit>.value(value: feedbackCubit!)
          : BlocProvider<FeedbackCubit>(
              create: (BuildContext ctx) => FeedbackCubit(
                feedbackRepository ??
                    FeedbackRepository(
                      baseUrl: Env.feedbackApiUrl,
                      apiKey: Env.feedbackApiKey,
                    ),
              )..init(),
            ),
    ],
    child: _PostDetailsViewContent(
      onPostUpdated: onPostUpdated,
      feedbackRepository: feedbackRepository,
    ),
  );
}

class _PostDetailsViewContent extends StatefulWidget {
  final Function()? onPostUpdated;
  final FeedbackRepository? feedbackRepository;

  const _PostDetailsViewContent({
    this.onPostUpdated,
    this.feedbackRepository,
  });

  @override
  State<_PostDetailsViewContent> createState() =>
      _PostDetailsViewContentState();
}

class _PostDetailsViewContentState extends State<_PostDetailsViewContent> {
  final TextEditingController _commentController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if comments are still loading
    final PostDetailsState currentState = context
        .read<PostDetailsCubit>()
        .state;
    if (currentState.commentsStatus == RequestStatus.loading) {
      context.showWarningSnackBar(
        message: LocaleKeys.post_wait_comments_loading.tr(),
      );
      return;
    }

    final bool success = await context.read<PostDetailsCubit>().createComment(
      _commentController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (success) {
      // Clear the comment input
      _commentController.clear();
      // Close the keyboard
      FocusScope.of(context).unfocus();
      // Notify parent that post was updated
      widget.onPostUpdated?.call();
      // Show success message
      context.showSuccessSnackBar(message: LocaleKeys.post_comment_added.tr());
      // Stay on post details page - don't pop!
    } else {
      context.showErrorSnackBar(message: LocaleKeys.post_comment_failed.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final Color secondaryColor =
        textTheme.bodySmall?.color ?? Colors.grey.shade600;
    final String languageCode = context.locale.languageCode;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.post_details_title.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: BlocBuilder<PostDetailsCubit, PostDetailsState>(
          builder: (BuildContext context, PostDetailsState state) => Column(
            children: <Widget>[
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<PostDetailsCubit>().refresh(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: <Widget>[
                      // Post header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                // Title
                                Text(
                                  state.post.title,
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Author and date
                                Row(
                                  children: <Widget>[
                                    // Avatar removed per design - show name directly
                                    Text(
                                      state.post.user.name,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '• ${state.post.createdAt.passedTime}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: secondaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Status badge
                          _buildStatusBadge(state.post.status),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Tags
                      if (state.post.tags.isNotEmpty)
                        BlocBuilder<FeedbackCubit, FeedbackState>(
                          builder:
                              (
                                BuildContext context,
                                FeedbackState feedbackState,
                              ) => Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: state.post.tags.map((String tag) {
                                  final FiderTag fiderTag = feedbackState.tags
                                      .firstWhere(
                                        (FiderTag t) => t.slug == tag,
                                        orElse: () => FiderTag(
                                          id: 0,
                                          name: tag,
                                          slug: '',
                                          color: '#AFD3CE',
                                          isPublic: true,
                                        ),
                                      );
                                  final Color tagColor = Color(
                                    int.parse(
                                      fiderTag.color.startsWith('#')
                                          ? fiderTag.color.replaceFirst(
                                              '#',
                                              'FF',
                                            )
                                          : 'FF${fiderTag.color}',
                                      radix: 16,
                                    ),
                                  );

                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tagColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: tagColor),
                                    ),
                                    child: Text(
                                      AppStrings.translateFeedbackTag(
                                        fiderTag.slug,
                                        languageCode,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: tagColor,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                        ),
                      const SizedBox(height: 16),

                      // Description (Markdown)
                      if (state.post.description.isNotEmpty)
                        Markdown(
                          data: state.post.description,
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          softLineBreak: true,
                          physics: const NeverScrollableScrollPhysics(),
                        ),
                      const SizedBox(height: 16),

                      // Like button and comment count
                      Row(
                        children: <Widget>[
                          AnimatedLikeButton(
                            initiallyLiked: state.post.hasVoted,
                            votesCount: state.post.votesCount,
                            onChanged: (bool liked) async {
                              await context
                                  .read<PostDetailsCubit>()
                                  .toggleVote();
                              // Also refresh the feedback list to update vote count
                              widget.onPostUpdated?.call();
                            },
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: kPrimaryColor100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: kPrimaryColor),
                            ),
                            child: Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.comment_outlined,
                                  size: 16,
                                  color: kPrimaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${state.comments.length}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Comments section
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            LocaleKeys.post_comments_label.tr(),
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: kDarkGreenColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${state.comments.length}',
                              style: textTheme.bodySmall?.copyWith(
                                color: kDarkGreenColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Comments list
                      if (state.commentsStatus == RequestStatus.loading)
                        ..._buildShimmerComments()
                      else if (state.comments.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          alignment: Alignment.center,
                          child: Column(
                            children: <Widget>[
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 48,
                                color: secondaryColor.withOpacity(0.5),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                LocaleKeys.post_no_comments.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: secondaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                LocaleKeys.post_be_first_comment.tr(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...state.comments.map(
                          (FiderComment comment) =>
                              CommentCard(comment: comment),
                        ),
                    ],
                  ),
                ),
              ),

              // Comment input
              SafeArea(
                top: false,
                child: Container(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 12,
                  ),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    border: Border(
                      top: BorderSide(
                        color: theme.dividerColor.withOpacity(0.1),
                      ),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: TextFormField(
                            controller: _commentController,
                            decoration: InputDecoration(
                              hintText: LocaleKeys.post_add_comment_hint.tr(),
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                color: secondaryColor.withOpacity(0.6),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              filled: true,
                              fillColor: theme.cardColor,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            maxLines: null,
                            maxLength: 1000,
                            buildCounter:
                                (
                                  BuildContext context, {
                                  required int currentLength,
                                  required bool isFocused,
                                  required int? maxLength,
                                }) => null,
                            validator: (String? value) {
                              if (value == null || value.trim().isEmpty) {
                                return LocaleKeys.post_comment_empty.tr();
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        BlocBuilder<PostDetailsCubit, PostDetailsState>(
                          builder:
                              (BuildContext context, PostDetailsState state) {
                                if (state.createCommentStatus ==
                                    RequestStatus.loading) {
                                  return const Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  );
                                }

                                return IconButton(
                                  onPressed: _submitComment,
                                  icon: const Icon(Icons.send),
                                  color: kDarkGreenColor,
                                  iconSize: 28,
                                );
                              },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    String statusText;
    switch (status.toLowerCase()) {
      case 'open':
        badgeColor = kBlueColor;
        statusText = LocaleKeys.status_open.tr();
        break;
      case 'planned':
        badgeColor = kOrangeColor;
        statusText = LocaleKeys.status_planned.tr();
        break;
      case 'started':
        badgeColor = kPurpleColor;
        statusText = LocaleKeys.status_started.tr();
        break;
      case 'completed':
        badgeColor = kGreenColor;
        statusText = LocaleKeys.status_completed.tr();
        break;
      case 'declined':
        badgeColor = kRedColor;
        statusText = LocaleKeys.status_declined.tr();
        break;
      default:
        badgeColor = kBlackColor800;
        statusText = status;
    }

    return Row(
      spacing: 8,
      children: <Widget>[
        // Status text
        Text(
          statusText,
          textAlign: TextAlign.center,
          style: context.textTheme.titleSmall,
        ),

        // Colored dot
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
        ),
      ],
    );
  }

  /// Build shimmer comments for loading state
  List<Widget> _buildShimmerComments() {
    final FiderComment dummyComment = FiderComment(
      id: 0,
      content: 'This is a placeholder comment for shimmer loading effect',
      createdAt: DateTime.now(),
      user: const FiderUser(
        id: 0,
        name: 'Loading User',
        email: '',
        role: 'user',
      ),
    );

    return List<Widget>.generate(
      3,
      (_) => CommentCard(comment: dummyComment, isShimmering: true),
    );
  }
}
