import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/subscription_badge.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:super_animations/super_animations.dart';

enum OrganizationRowAction { none, expand, selectBranch }

class OrganizationCard extends StatelessWidget {
  final Organization organization;
  final VoidCallback onSelect;
  final ValueChanged<Salon>? onBranchSelect;
  final String? switchingBranchId;
  final VoidCallback? onAddBranch;
  final bool isExpanded;
  final bool isLoading;
  final String? activeBranchId;
  final bool canGetTrial;

  const OrganizationCard({
    required this.organization,
    required this.onSelect,
    this.onBranchSelect,
    this.switchingBranchId,
    this.isExpanded = true,
    this.onAddBranch,
    this.isLoading = false,
    this.activeBranchId,
    this.canGetTrial = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final List<Salon> branches = organization.salons.toList();
    final AppColors appColors = theme.extension<AppColors>()!;
    final AppTextStyles appTextStyles = theme.extension<AppTextStyles>()!;
    final Salon? salon =
        organization.defaultSalon ??
        (branches.isNotEmpty ? branches.first : null);
    final String? imageUrl = salon?.imagePath;
    final bool hasImage = imageUrl?.isNotEmpty ?? false;
    final String address = salon?.placeGeometry?.address?.trim() ?? '';
    final bool hasManyBranches = branches.length > 1;

    return Skeletonizer(
      enabled: isLoading,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: kDefaultRadius,
          border: Border.all(color: colorScheme.primary.withValues(alpha: 30)),
          color: appColors.surface,
        ),
        child: Column(
          children: <Widget>[
            // Organization card
            Padding(
              padding: const EdgeInsets.all(12),
              child: _OrganizationRow(
                actionType: !isExpanded
                    ? OrganizationRowAction.expand
                    : hasManyBranches
                    ? OrganizationRowAction.none
                    : OrganizationRowAction.selectBranch,
                salon: salon,
                imageUrl: imageUrl,
                hasImage: hasImage,
                address: address,
                isActiveBranch: activeBranchId == salon?.id,
                switchingBranchId: switchingBranchId,
                hasSubscription: organization.subscription?.isActive ?? false,
                canGetTrial: canGetTrial,
                onSelect: !isExpanded
                    ? onSelect
                    : () {
                        if (salon != null) {
                          onBranchSelect?.call(salon);
                        }
                      },
              ),
            ),

            // Expandable area for branches
            SuperAnimatedVisibility(
              visible: isExpanded,
              animations: <SuperAnimationStep>[
                const SuperAnimationStep.size(
                  begin: 0.0,
                  end: 1.0,
                  axisAlignment: 0,
                  axis: Axis.vertical,
                  curve: Curves.easeOut,
                ),
                const SuperAnimationStep.fade(
                  begin: 0,
                  end: 1,
                  curve: Curves.easeOut,
                ),
              ],
              child: Column(
                children: <Widget>[
                  // Branches list
                  if (hasManyBranches) ...<Widget>[
                    // Title for branches
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          LocaleKeys.salon_branches.tr(),
                          style: appTextStyles.titleMedium.copyWith(
                            color: appColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    ...branches.map(
                      (Salon branchSalon) => Column(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: _OrganizationRow(
                              actionType: OrganizationRowAction.selectBranch,
                              salon: branchSalon,
                              imageUrl: branchSalon.imagePath,
                              hasImage:
                                  (branchSalon.imagePath?.isNotEmpty ?? false),
                              address:
                                  branchSalon.placeGeometry?.addressAr
                                      ?.trim() ??
                                  '',
                              isActiveBranch: branchSalon.id == activeBranchId,
                              switchingBranchId: switchingBranchId,
                              onSelect: () {
                                onBranchSelect?.call(branchSalon);
                              },
                            ),
                          ),
                          Divider(height: 1, color: appColors.outlineVariant),
                        ],
                      ),
                    ),
                  ],

                  // Add branch button
                  if (onAddBranch != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                        child: IndicatorButton(
                          outlined: true,
                          isLoading: false,
                          onPressed: () {onAddBranch?.call();},
                          text: LocaleKeys.add_branch.tr(),
                        ),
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
}

class _OrganizationRow extends StatelessWidget {
  final Salon? salon;
  final String? imageUrl;
  final bool hasImage;
  final String address;
  final bool isActiveBranch;
  final String? switchingBranchId;
  final VoidCallback onSelect;
  final OrganizationRowAction actionType;
  final bool? hasSubscription;
  final bool canGetTrial;

  const _OrganizationRow({
    required this.salon,
    required this.imageUrl,
    required this.hasImage,
    required this.address,
    required this.isActiveBranch,
    required this.switchingBranchId,
    required this.onSelect,
    required this.actionType,
    this.hasSubscription,
    this.canGetTrial = true,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final AppColors appColors = theme.extension<AppColors>()!;
    final AppTextStyles appTextStyles = theme.extension<AppTextStyles>()!;

    return Row(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Avatar(
          size: 48,
          imageUrl: hasImage ? imageUrl : null,
          name: salon?.name,
          border: hasSubscription ?? false
              ? Border.all(color: kOrangeColor200, width: 2)
              : null,
          backgroundColor: appColors.surfaceContainer,
          placeholder: Icon(Icons.storefront, color: appColors.onSurface),
        ),

        Expanded(
          child: Column(
            // spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Salon name with badge; wrap onto new line if space is tight
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.start,
                runAlignment: WrapAlignment.start,
                alignment: WrapAlignment.start,
                children: <Widget>[
                  Skeleton.leaf(
                    child: Text(
                      salon?.name ?? '',
                      textAlign: TextAlign.start,
                      style: appTextStyles.titleMedium.copyWith(
                    color: appColors.onSurface,
                  ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Subscription badge
                  if (hasSubscription != null)
                    SubscriptionBadge(
                      hasSubscription: hasSubscription ?? false,
                      canGetTrial: canGetTrial,
                    ),
                ],
              ),

              // Salon address
              if (address.isNotEmpty)
                Skeleton.leaf(
                  child: Text(
                    address,
                    textAlign: TextAlign.start,
                    style: appTextStyles.labelSmall.copyWith(
                      color: appColors.onSurfaceSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

              // Salon rating
              const SizedBox(height: 4),
              Skeleton.leaf(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '4.5',
                      style: appTextStyles.labelMedium.copyWith(
                        color: appColors.onSurfaceSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        kGap0,

        IntrinsicHeight(
          child: Column(
            spacing: 5,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.max,
            children: <Widget>[
              if (actionType != OrganizationRowAction.none)
                Align(
                  alignment: AlignmentDirectional.bottomEnd,
                  child: actionType == OrganizationRowAction.expand
                      ? Skeleton.ignore(
                          child: ClipRRect(
                            borderRadius: kDefaultRadius,
                            child: Material(
                              color: appColors.selectedCardBackground,
                              child: InkWell(
                                onTap: onSelect,
                                overlayColor: WidgetStatePropertyAll(
                                  appColors.onSelectedCard.withValues(alpha: 0.1),
                                ),
                                child: SizedBox(
                                  width: 100,
                                  height: 36,
                                  child: Center(
                                    child: Text(
                                      LocaleKeys.enter.tr(),
                                      style: appTextStyles.labelLarge.copyWith(
                                        color: appColors.onSelectedCard,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : isActiveBranch
                      ? Container(
                          width: 100,
                          height: 36,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: kDefaultRadius,
                          ),
                          child: Text(
                            LocaleKeys.active.tr(),
                            style: appTextStyles.titleMedium.copyWith(
                              color: appColors.onPrimaryContainer,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : Skeleton.ignore(
                          child: ClipRRect(
                            borderRadius: kDefaultRadius,
                            child: Material(
                              color: switchingBranchId != null
                                  ? appColors.selectedCardBackground.withValues(alpha: 0.5)
                                  : appColors.selectedCardBackground,
                              child: InkWell(
                                onTap: switchingBranchId != null ? null : onSelect,
                                overlayColor: WidgetStatePropertyAll(
                                  appColors.onSelectedCard.withValues(alpha: 0.1),
                                ),
                                child: SizedBox(
                                  width: 100,
                                  height: 36,
                                  child: Center(
                                    child: SuperAnimatedListSwitcher(
                                      currentIndex: switchingBranchId == salon?.id
                                          ? 1
                                          : 0,
                                      items: <Widget>[
                                        Text(
                                          LocaleKeys.enter.tr(),
                                          key: const ValueKey<int>(0),
                                          style: appTextStyles.labelLarge.copyWith(
                                            color: appColors.onSelectedCard,
                                          ),
                                        ),
                                        LoadingAnimationWidget.staggeredDotsWave(
                                          key: const ValueKey<int>(1),
                                          size: 26,
                                          color: appColors.onSelectedCard,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
