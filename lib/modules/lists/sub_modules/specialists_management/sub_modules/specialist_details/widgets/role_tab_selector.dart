part of '../specialist_details_view.dart';

class RoleTabSelector extends StatelessWidget {
  final List<UserRole> availableRoles;
  final List<UserRole> currentRoles;
  final void Function(User)? onSpecialistUpdated;
  final bool Function() isFunctionActionAccessible;
  final TextTheme textTheme;
  final bool isLoading;

  const RoleTabSelector({
    required this.availableRoles,
    required this.currentRoles,
    required this.onSpecialistUpdated,
    required this.isFunctionActionAccessible,
    required this.textTheme,
    this.isLoading = false,
    super.key,
  });

  String? _getRoleDescription(UserRole role, BuildContext context) {
    if (role.description.isNotBlank) {
      return role.description;
    }

    // Try to get description from remote config first
    final String? remoteDescription = UIElements.remote.getRoleDescription(
      role.value,
      context.locale.languageCode,
    );

    if (remoteDescription != null && remoteDescription.isNotEmpty) {
      return remoteDescription;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = context.appColors;

    return Skeletonizer(
      enabled: isLoading,
      child: Container(
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: BorderRadius.circular(kRadius),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: appColors.shadow,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.security_rounded,
                    color: appColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          LocaleKeys.team_member_role.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          LocaleKeys.select_role_for_team_member.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: appColors.onSurfaceHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Skeleton.leaf(
              child: Column(
                children: availableRoles.asMap().entries.map((
                  MapEntry<int, UserRole> entry,
                ) {
                  final int index = entry.key;
                  final UserRole role = entry.value;
                  final bool isSelected = currentRoles.any(
                    (UserRole r) => r.value == role.value,
                  );
                  final bool isLastSelectedRole =
                      isSelected && currentRoles.length == 1;
                  final String? roleDescription = _getRoleDescription(
                    role,
                    context,
                  );

                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 300 + (index * 50)),
                    curve: Curves.easeOutCubic,
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    builder:
                        (BuildContext context, double value, Widget? child) =>
                            Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: Opacity(opacity: value, child: child),
                            ),
                    child: AnimatedScale(
                      scale: isSelected ? 1.02 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: isLastSelectedRole
                                ? null
                                : () {
                                    PremiumHelper.wrapMethodWithPremium(() {
                                      if (!isFunctionActionAccessible()) {
                                        return;
                                      }

                                      HapticFeedback.lightImpact();

                                      context
                                          .read<SpecialistDetailsCubit>()
                                          .changeRole(role: role)
                                          .then(
                                            (
                                              Either<ApiException, User> value,
                                            ) => value.fold(
                                              (ApiException l) =>
                                                  context.showErrorSnackBar(
                                                    message: l.message,
                                                  ),
                                              (User r) {
                                                onSpecialistUpdated?.call(r);
                                                context.showSuccessSnackBar(
                                                  message: LocaleKeys
                                                      .role_updated_successfully
                                                      .tr(),
                                                );
                                              },
                                            ),
                                          );
                                    }, context: context);
                                  },
                            borderRadius: BorderRadius.circular(12),
                            child: Ink(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? appColors.primaryContainerMuted
                                    : appColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? appColors.primary
                                      : appColors.inputBorder,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: isSelected
                                    ? <BoxShadow>[
                                        BoxShadow(
                                          color: appColors.primaryOutlineMedium,
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                children: <Widget>[
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeInOut,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? appColors.primaryOutlineMedium
                                          : appColors.inputBorder,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      role.icon,
                                      color: isSelected
                                          ? appColors.primary
                                          : appColors.dragHandle,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      spacing: 4,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          role.name,
                                          style: textTheme.titleSmall?.copyWith(
                                            color: isSelected
                                                ? appColors.onSurface
                                                : appColors.onSurfaceSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        if (roleDescription.isNotBlank)
                                          Text(
                                            roleDescription ?? '',
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      appColors.onSurfaceHint,
                                                ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),
                                  AnimatedScale(
                                    scale: isSelected ? 1.1 : 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeInOut,
                                    child: Checkbox(
                                      value: isSelected,
                                      onChanged:
                                          null, // Handled by InkWell onTap
                                      activeColor: appColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
