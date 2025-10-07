import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/create_post/cubit/create_post_cubit.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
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

  const _CreatePostViewContent({Key? key, this.onPostCreated})
    : super(key: key);

  @override
  State<_CreatePostViewContent> createState() => _CreatePostViewContentState();
}

class _CreatePostViewContentState extends State<_CreatePostViewContent> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final List<String> _selectedTags = <String>[];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final bool success = await context.read<CreatePostCubit>().createPost(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      tags: _selectedTags,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      widget.onPostCreated?.call();
      context.appRouter.maybePop();
      context.showSuccessSnackBar(message: LocaleKeys.create_post_success.tr());
    } else {
      context.showErrorSnackBar(message: LocaleKeys.create_post_failed.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final String languageCode = context.locale.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.create_post_title.tr()),
        actions: <Widget>[
          BlocBuilder<CreatePostCubit, CreatePostState>(
            builder: (BuildContext context, CreatePostState state) {
              if (state.requestStatus == RequestStatus.loading) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }

              return TextButton(
                onPressed: _submitPost,
                child: Text(
                  LocaleKeys.create_post_submit.tr(),
                  style: textTheme.titleMedium?.copyWith(
                    color: kPrimaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<FeedbackCubit, FeedbackState>(
        builder: (BuildContext context, FeedbackState feedbackState) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: <Widget>[
              // Title Field
              Text(
                LocaleKeys.create_post_title_label.tr(),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: LocaleKeys.create_post_title_hint.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                ),
                maxLength: 100,
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return LocaleKeys.create_post_title_required.tr();
                  }
                  if (value.trim().length < 10) {
                    return LocaleKeys.create_post_title_min.tr();
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Tags Selection
              Text(
                LocaleKeys.create_post_tags_label.tr(),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (feedbackState.tags.isEmpty)
                const Center(child: CircularProgressIndicator())
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: feedbackState.tags.map((FiderTag tag) {
                    final bool isSelected = _selectedTags.contains(tag.slug);
                    final Color tagColor = Color(
                      int.parse(
                        tag.color.startsWith('#')
                            ? tag.color.replaceFirst('#', 'FF')
                            : 'FF${tag.color}',
                        radix: 16,
                      ),
                    );

                    return FilterChip(
                      label: Text(
                        AppStrings.translateFeedbackTag(tag.slug, languageCode),
                      ),
                      selected: isSelected,
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _selectedTags.add(tag.slug);
                          } else {
                            _selectedTags.remove(tag.slug);
                          }
                        });
                      },
                      backgroundColor: tagColor.withOpacity(0.1),
                      selectedColor: tagColor.withOpacity(0.3),
                      checkmarkColor: tagColor,
                      labelStyle: TextStyle(
                        color: tagColor,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      side: BorderSide(color: tagColor),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 24),

              // Description Field
              Text(
                LocaleKeys.create_post_description_label.tr(),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                LocaleKeys.create_post_supports_markdown.tr(),
                style: textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  hintText: LocaleKeys.create_post_description_hint.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                ),
                maxLines: 10,
                minLines: 5,
                maxLength: 5000,
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return LocaleKeys.create_post_description_required.tr();
                  }
                  if (value.trim().length < 20) {
                    return LocaleKeys.create_post_description_min.tr();
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
