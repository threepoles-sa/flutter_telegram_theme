import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/create_post/cubit/create_post_cubit.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/data/models/request_status.dart';

@RoutePage()
class CreatePostView extends StatelessWidget {
  final Function()? onPostCreated;
  final FeedbackRepository? feedbackRepository;
  final FeedbackCubit? feedbackCubit;

  const CreatePostView({
    super.key,
    this.onPostCreated,
    this.feedbackRepository,
    this.feedbackCubit,
  });

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <BlocProvider<dynamic>>[
      BlocProvider<CreatePostCubit>(
        create: (BuildContext ctx) => CreatePostCubit(
          feedbackRepository ??
              FeedbackRepository(
                baseUrl: Env.feedbackApiUrl,
                apiKey: Env.feedbackApiKey,
              ),
        ),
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
    child: _CreatePostViewContent(onPostCreated: onPostCreated),
  );
}

class _CreatePostViewContent extends StatefulWidget {
  final Function()? onPostCreated;

  const _CreatePostViewContent({this.onPostCreated});

  @override
  State<_CreatePostViewContent> createState() => _CreatePostViewContentState();
}

class _CreatePostViewContentState extends State<_CreatePostViewContent> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  // selection and validation moved to CreatePostCubit

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    final String? selectedTag = context
        .read<CreatePostCubit>()
        .state
        .selectedTagSlug;

    if (selectedTag == null) {
      context.read<CreatePostCubit>().showTagValidationError();
    }

    final bool isFormValid = _formKey.currentState!.validate();

    if (!isFormValid || selectedTag == null) {
      if (isFormValid && selectedTag == null) {
        context.showErrorSnackBar(
          message: LocaleKeys.create_post_tags_required.tr(),
        );
      }
      return;
    }

    final List<String> tags = <String>[selectedTag];

    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();

    // Show loading state normally
    final CreatePostCubit createPostCubit = context.read<CreatePostCubit>();
    final bool success = await createPostCubit.createPost(
      title: title,
      description: description,
      tags: tags,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      final FeedbackCubit feedbackCubit = context.read<FeedbackCubit>();

      // Get the real post from the cubit (from step 3 of API call)
      final FiderPost? createdPost = createPostCubit.state.createdPost;

      if (createdPost != null) {
        // Add the real post to list immediately after success
        feedbackCubit.addPostOptimistically(createdPost);
      }

      // Close the view
      context.appRouter.maybePop();
      context.showSuccessSnackBar(message: LocaleKeys.create_post_success.tr());

      // Refresh list in background to ensure consistency
      feedbackCubit.refreshInBackground();
      widget.onPostCreated?.call();
    } else {
      context.showErrorSnackBar(message: LocaleKeys.create_post_failed.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final String languageCode = context.locale.languageCode;
    final ColorScheme colorScheme = theme.colorScheme;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.create_post_title.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: BlocBuilder<FeedbackCubit, FeedbackState>(
                    builder: (BuildContext context, FeedbackState feedbackState) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Header Section with Icon
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: <Color>[
                                  colorScheme.primary,
                                  colorScheme.surfaceBright,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: colorScheme.primary.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 40,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            LocaleKeys.create_post_header.tr(),
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            LocaleKeys.create_post_subtitle.tr(),
                            style: textTheme.bodyMedium?.copyWith(
                              color: textTheme.bodySmall?.color,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Title Field Card
                        _buildSectionCard(
                          context: context,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                LocaleKeys.create_post_title_label.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                LocaleKeys.create_post_title_hint.tr(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: textTheme.bodySmall?.color,
                                ),
                              ),
                              const SizedBox(height: 12),
                              BorderlessTextField(
                                controller: _titleController,
                                labelWidget: Text(
                                  LocaleKeys.create_post_title_placeholder.tr(),
                                ),
                                validator: (String? value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return LocaleKeys.create_post_title_required
                                        .tr();
                                  }
                                  if (value.trim().length < 10) {
                                    return LocaleKeys.create_post_title_min
                                        .tr();
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Tags Selection Card
                        _buildSectionCard(
                          context: context,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                LocaleKeys.create_post_tags_label.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                LocaleKeys.create_post_tags_hint.tr(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: textTheme.bodySmall?.color,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (feedbackState.tags.isEmpty)
                                const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else
                                BlocBuilder<CreatePostCubit, CreatePostState>(
                                  builder:
                                      (
                                        BuildContext ctx,
                                        CreatePostState createState,
                                      ) {
                                        final String? selected =
                                            createState.selectedTagSlug;

                                        return SizedBox(
                                          width: double.infinity,
                                          child: Wrap(
                                            spacing: 10,
                                            runSpacing: 10,
                                            children: feedbackState.tags.map((
                                              FiderTag tag,
                                            ) {
                                              final bool isSelected =
                                                  selected == tag.slug;
                                              final Color tagColor = Color(
                                                int.parse(
                                                  tag.color.startsWith('#')
                                                      ? tag.color.replaceFirst(
                                                          '#',
                                                          'FF',
                                                        )
                                                      : 'FF${tag.color}',
                                                  radix: 16,
                                                ),
                                              );

                                              return GestureDetector(
                                                onTap: () {
                                                  ctx
                                                      .read<CreatePostCubit>()
                                                      .selectTag(tag.slug);
                                                },
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 200,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 10,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? tagColor.withOpacity(
                                                            0.15,
                                                          )
                                                        : tagColor.withOpacity(
                                                            0.05,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    border: Border.all(
                                                      color: tagColor,
                                                      width: isSelected ? 2 : 1,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: <Widget>[
                                                      if (isSelected) ...<
                                                        Widget
                                                      >[
                                                        Icon(
                                                          Icons.check_circle,
                                                          size: 16,
                                                          color: tagColor,
                                                        ),
                                                        const SizedBox(
                                                          width: 6,
                                                        ),
                                                      ],
                                                      Text(
                                                        AppStrings.translateFeedbackTag(
                                                          tag.slug,
                                                          languageCode,
                                                        ),
                                                        style: TextStyle(
                                                          color: tagColor,
                                                          fontWeight: isSelected
                                                              ? FontWeight.bold
                                                              : FontWeight.w600,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        );
                                      },
                                ),
                              BlocBuilder<CreatePostCubit, CreatePostState>(
                                builder:
                                    (BuildContext ctx, CreatePostState s) =>
                                        s.showTagValidationError
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              top: 12.0,
                                            ),
                                            child: Text(
                                              LocaleKeys
                                                  .create_post_tags_required
                                                  .tr(),
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(color: kRedColor),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Description Field Card
                        _buildSectionCard(
                          context: context,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                LocaleKeys.create_post_description_label.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                LocaleKeys.create_post_description_hint.tr(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: textTheme.bodySmall?.color,
                                ),
                              ),
                              const SizedBox(height: 12),
                              BorderlessTextField(
                                labelWidget: Text(
                                  LocaleKeys.create_post_description_placeholder
                                      .tr(),
                                ),
                                controller: _descriptionController,
                                maxLines: 10,
                                validator: (String? value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return LocaleKeys
                                        .create_post_description_required
                                        .tr();
                                  }
                                  if (value.trim().length < 20) {
                                    return LocaleKeys
                                        .create_post_description_min
                                        .tr();
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),

              // Submit Button
              Container(
                padding: const EdgeInsets.all(20),
                child: SafeArea(
                  top: false,
                  child: BlocBuilder<CreatePostCubit, CreatePostState>(
                    builder: (BuildContext context, CreatePostState state) =>
                        IndicatorButton(
                          onPressed: _submitPost,
                          text: LocaleKeys.create_post_submit.tr(),
                          isLoading:
                              state.requestStatus == RequestStatus.loading,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ).webMax(),
      ),
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required Widget child,
  }) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: context.appTheme.cardColor,
      borderRadius: BorderRadius.circular(8),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}
