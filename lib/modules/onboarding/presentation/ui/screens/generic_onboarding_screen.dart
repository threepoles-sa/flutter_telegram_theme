import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_option_card.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';

class GenericOnboardingScreen extends StatelessWidget {
  final OnboardingScreenModel model;

  const GenericOnboardingScreen({required this.model, super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OnboardingCubit, OnboardingState>(
    builder: (BuildContext context, OnboardingState state) {
      final String sectionKey = model.sectionKey ?? model.id.toString();
      final List<int> selectedIds = state.getSelectedOptionIds(sectionKey);
      final int? selectedAnswerId = selectedIds.firstOrNull;
      final String languageCode = context.locale.languageCode;

      final String title = model.getTitle(languageCode);
      final String? subtitle = model.getSubtitle(languageCode);
      final String? description = model.getDescription(languageCode);

      final bool isTextType = model.sectionType == OnboardingSectionType.text;
      final bool isMultiChoiceWithLimit =
          model.sectionType == OnboardingSectionType.multiChoice &&
          model.maxSelections != null;
      final IconData? screenIcon =
          model.icon ?? (isTextType ? Icons.info_outline : null);

      return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // Title Header section
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 900),
                child: isMultiChoiceWithLimit
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              title,
                              style: OnboardingStyles.titleStyle(context),
                            ),
                          ),
                          Text(
                            '${selectedIds.length}/${model.maxSelections}',
                            style: OnboardingStyles.titleStyle(context)
                                .copyWith(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      )
                    : Center(
                        child: Text(
                          title,
                          style: isTextType
                              ? OnboardingStyles.headlineStyle(
                                  context,
                                ).copyWith(
                                  color: Colors.white60,
                                  fontWeight: FontWeight.w500,
                                )
                              : OnboardingStyles.titleStyle(context),
                          textAlign: TextAlign.center,
                        ),
                      ),
              ),

              if (isTextType) ...<Widget>[
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (model.image != null &&
                            model.image!.isNotEmpty) ...<Widget>[
                          StaggeredAnimationItem(
                            delay: const Duration(milliseconds: 800),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: CachedNetworkImage(
                                imageUrl: model.image!,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                placeholder:
                                    (BuildContext context, String url) =>
                                        screenIcon != null
                                        ? Icon(
                                            screenIcon,
                                            size: 80,
                                            color: Colors.white70,
                                          )
                                        : const SizedBox(height: 200),
                                errorWidget:
                                    (
                                      BuildContext context,
                                      String url,
                                      Object error,
                                    ) => screenIcon != null
                                    ? Icon(
                                        screenIcon,
                                        size: 80,
                                        color: Colors.white70,
                                      )
                                    : const Icon(
                                        Icons.error,
                                        size: 80,
                                        color: Colors.white70,
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ] else if (screenIcon != null) ...<Widget>[
                          StaggeredAnimationItem(
                            delay: const Duration(milliseconds: 800),
                            child: Icon(
                              screenIcon,
                              size: 80,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        if (subtitle != null)
                          StaggeredAnimationItem(
                            delay: const Duration(milliseconds: 700),
                            child: Text(
                              subtitle,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (description != null) ...<Widget>[
                          const SizedBox(height: 12),
                          StaggeredAnimationItem(
                            delay: const Duration(milliseconds: 600),
                            child: Text(
                              description,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 150),
              ] else ...<Widget>[
                // Layout for Selection Screens
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 8),
                  StaggeredAnimationItem(
                    delay: const Duration(milliseconds: 800),
                    child: Text(
                      subtitle,
                      style: OnboardingStyles.subtitleStyle(context),
                      textAlign: isMultiChoiceWithLimit
                          ? TextAlign.start
                          : TextAlign.center,
                    ),
                  ),
                ],
                if (description != null) ...<Widget>[
                  const SizedBox(height: 12),
                  StaggeredAnimationItem(
                    delay: const Duration(milliseconds: 700),
                    child: Text(
                      description,
                      style: OnboardingStyles.bodyStyle(context),
                      textAlign: isMultiChoiceWithLimit
                          ? TextAlign.start
                          : TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Expanded(
                  child: ListView(
                    children: <Widget>[
                      if (model.sectionType.requiresSelection)
                        ...List<Widget>.generate(model.options?.length ?? 0, (
                          int index,
                        ) {
                          final OnboardingOptionModel option =
                              model.options![index];
                          final int? answerId = option.answerId;
                          final bool isSelected =
                              answerId != null &&
                              (model.sectionType ==
                                      OnboardingSectionType.singleChoice
                                  ? selectedAnswerId == answerId
                                  : selectedIds.contains(answerId));

                          return StaggeredAnimationItem(
                            delay: Duration(milliseconds: 850 - (index * 100)),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: OnboardingOptionCard(
                                title: option.getText(languageCode),
                                subtitle: option.getDescription(languageCode),
                                icon: option.icon ?? Icons.help_outline,
                                imageUrl: option.image,
                                selected: isSelected,
                                onTap: () {
                                  if (answerId != null) {
                                    if (model.sectionType ==
                                        OnboardingSectionType.singleChoice) {
                                      context
                                          .read<OnboardingCubit>()
                                          .selectSingleOption(
                                            sectionKey: sectionKey,
                                            answerId: answerId,
                                          );
                                    } else {
                                      if (!isSelected &&
                                          model.maxSelections != null &&
                                          selectedIds.length >=
                                              model.maxSelections!) {
                                        return;
                                      }
                                      context
                                          .read<OnboardingCubit>()
                                          .toggleSelection(
                                            sectionKey: sectionKey,
                                            answerId: answerId,
                                            maxSelections: model.maxSelections,
                                          );
                                    }
                                  }
                                },
                              ),
                            ),
                          );
                        }),

                      // Handling showField logic for the primary selection
                      if (selectedAnswerId != null &&
                          model.sectionType ==
                              OnboardingSectionType.singleChoice)
                        _buildConditionalField(
                          context,
                          state,
                          sectionKey,
                          selectedAnswerId,
                        ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  Widget _buildConditionalField(
    BuildContext context,
    OnboardingState state,
    String sectionKey,
    int selectedAnswerId,
  ) {
    final OnboardingOptionModel? selectedOption = model.options?.firstWhere(
      (OnboardingOptionModel o) => o.answerId == selectedAnswerId,
      orElse: () =>
          const OnboardingOptionModel(id: '', text: <String, String>{}),
    );

    if (selectedOption == null) {
      return const SizedBox.shrink();
    }

    final String languageCode = context.locale.languageCode;
    final List<OnboardingOptionModel>? otherOptions = selectedOption
        .getOtherOptions();
    final String? fieldTitle = selectedOption.getFieldTitle(languageCode);
    final String? fieldHint = selectedOption.getFieldHint(languageCode);
    final List<int> allSelectedIds = state.getSelectedOptionIds(sectionKey);
    
    // Check what to show independently:
    // - other_options: show if array exists and not empty
    // - text field: show if showField is true
    final bool hasOtherOptions = otherOptions != null && otherOptions.isNotEmpty;
    final bool hasTextField = selectedOption.showField;
    
    // If neither, don't render anything
    if (!hasOtherOptions && !hasTextField) {
      return const SizedBox.shrink();
    }

    return StaggeredAnimationItem(
      delay: const Duration(milliseconds: 850),
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Other options grid - shows based on array presence
            if (hasOtherOptions)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: otherOptions.map((OnboardingOptionModel o) {
                    final int? otherAnswerId = o.answerId;
                    final bool isOtherSelected =
                        otherAnswerId != null &&
                        allSelectedIds.contains(otherAnswerId);
                    return OnboardingOptionCard(
                      title: o.getText(languageCode),
                      icon: o.icon ?? Icons.help_outline,
                      imageUrl: o.image,
                      selected: isOtherSelected,
                      dense: true,
                      onTap: () {
                        if (otherAnswerId != null) {
                          context
                              .read<OnboardingCubit>()
                              .toggleOtherOptionSelection(
                                sectionKey: sectionKey,
                                otherOptionAnswerId: otherAnswerId,
                              );
                        }
                      },
                    );
                  }).toList(),
                ),
              ),
            // Text field - shows based on showField flag
            if (hasTextField) ...<Widget>[
              if (fieldTitle != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    fieldTitle,
                    style: OnboardingStyles.bodyStyle(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              TextFormField(
                initialValue: state.getOptionText(sectionKey, selectedAnswerId) ?? '',
                style: const TextStyle(color: Colors.white),
                cursorColor: kSecondaryColor,
                onChanged: (String v) =>
                    context.read<OnboardingCubit>().updateTextInput(
                      sectionKey: sectionKey,
                      answerId: selectedAnswerId,
                      textInput: v,
                    ),
                decoration: OnboardingStyles.textFieldDecoration(
                  label: fieldHint ?? LocaleKeys.optional.tr(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
