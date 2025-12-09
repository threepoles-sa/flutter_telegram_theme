part of '../specialist_details_view.dart';

class RoleTabSelector extends StatelessWidget {
  final List<UserRole> availableRoles;
  final UserRole currentRole;
  final void Function(User)? onSpecialistUpdated;
  final bool Function() isFunctionActionAccessible;
  final TextTheme textTheme;
  final bool isLoading;

  const RoleTabSelector({
    required this.availableRoles,
    required this.currentRole,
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
    final int selectedIndex = availableRoles.indexOf(currentRole);
    final String? roleDescription = _getRoleDescription(currentRole, context);

    return Skeletonizer(
      enabled: isLoading,
      child: Container(
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(kRadius),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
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
                  const Icon(
                    Icons.security_rounded,
                    color: kPrimaryColor,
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
                            color: kDarkWhiteColor500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Skeleton.leaf(
              child: DefaultTabController(
                length: availableRoles.length,
                initialIndex: selectedIndex >= 0 ? selectedIndex : 0,
                child: Column(
                  children: <Widget>[
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: kWhiteColor100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TabBar(
                        onTap: (int index) {
                          final UserRole selectedRole = availableRoles[index];
                          if (selectedRole != currentRole) {
                            PremiumHelper.wrapMethodWithPremium(() {
                              if (!isFunctionActionAccessible()) {
                                return;
                              }

                              HapticFeedback.lightImpact();

                              context
                                  .read<SpecialistDetailsCubit>()
                                  .changeRole(role: selectedRole)
                                  .then(
                                    (Either<ApiException, User> value) =>
                                        value.fold(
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
                          }
                        },
                        tabs: availableRoles
                            .map(
                              (UserRole role) => Tab(
                                height: 80,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12.0,
                                  ),
                                  child: Column(
                                    spacing: 6,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Icon(role.icon, size: 18),
                                      Flexible(
                                        child: AutoSizeText(
                                          role.name,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          wrapWords: false,
                                          minFontSize: 10,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),

                    roleDescription.isBlank
                        ? const Gap(16)
                        : AnimatedSwitcher(
                            duration: kFastAnimationDuration,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) =>
                                    ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutBack,
                                      ),
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    ),
                            child: Container(
                              key: Key('role_description_${currentRole.name}'),
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                roleDescription ?? '',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: kDarkWhiteColor500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
