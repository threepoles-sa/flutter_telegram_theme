import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/role_editing/cubit/role_editing_cubit.dart';
import 'package:salon_template/services/ui_remote_elements.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

@RoutePage()
class RoleEditingView extends StatelessWidget {
  final User? specialist;
  final List<UserRole>? preselectedRoles;
  final void Function(User)? onRoleUpdated;
  final bool pickOnly;
  final bool showAppBar;

  const RoleEditingView({
    super.key,
    this.specialist,
    this.preselectedRoles,
    this.onRoleUpdated,
    this.pickOnly = false,
    this.showAppBar = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.appRouter;
    final bool hasPremium = PremiumHelper.isPremiumUser;
    final AppColors appColors = context.appColors;

    return MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<RoleEditingCubit>(
          create: (BuildContext context) => RoleEditingCubit(
            specialist: specialist,
            initialRoles: preselectedRoles,
          ),
        ),
        BlocProvider<AvailableRolesCubit>.value(
          value: GetIt.I<AvailableRolesCubit>(),
        ),
      ],
      child: BlocListener<RoleEditingCubit, RoleEditingState>(
        // Only listen for save results when not in pick-only (local) mode
        listenWhen: (RoleEditingState previous, RoleEditingState current) =>
            !pickOnly && previous.requestStatus != current.requestStatus,
        listener: (BuildContext context, RoleEditingState state) {
          if (state.requestStatus.isSuccess) {
            context.showSuccessSnackBar(
              message: LocaleKeys.role_updated_successfully.tr(),
            );
            onRoleUpdated?.call(state.specialist ?? kNullUser);
            appRouter.maybePop();
          } else if (state.requestStatus.isFailure) {
            context.showErrorSnackBar(
              message: state.errorMessage ?? LocaleKeys.error.tr(),
            );
          }
        },
        child: Scaffold(
          appBar: !pickOnly || showAppBar
              ? AppBar(
                  title: Text(LocaleKeys.team_member_role.tr()),
                  backgroundColor: Theme.of(context).colorScheme.surface,
                )
              : null,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Specialist info card
                        BlocBuilder<RoleEditingCubit, RoleEditingState>(
                          buildWhen:
                              (
                                RoleEditingState previous,
                                RoleEditingState current,
                              ) => previous.specialist != current.specialist,
                          builder:
                              (BuildContext context, RoleEditingState state) {
                                final User? specialist = state.specialist;

                                return specialist == null
                                    ? kEmptyWidget
                                    : CustomListTile(
                                        selectable: false,
                                        leadingHeight: 80,
                                        image: specialist.imgUrl.isBlank
                                            ? kPersonPlaceholder.image
                                            : CachedNetworkImageProvider(
                                                specialist.imgUrl ?? '',
                                              ),
                                        title: Text(
                                          specialist.name,
                                          style: textTheme.titleLarge,
                                        ),
                                        subTitle1: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                          ),
                                          child: Text(
                                            ((specialist.dialCode ?? '') +
                                                    (specialist.phoneNumber ??
                                                        ''))
                                                .formatPhoneNumber,
                                            textDirection: TextDirection.ltr,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ),
                                      );
                              },
                        ),

                        if (!pickOnly) ...<Widget>[
                          const SizedBox(height: 24),

                          // Role label with tooltip
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              LocaleKeys.team_member_role.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],

                        // Role selection cards
                        BlocBuilder<AvailableRolesCubit, AvailableRolesState>(
                          builder:
                              (
                                BuildContext context,
                                AvailableRolesState rolesState,
                              ) {
                                // Show skeleton loading while fetching roles
                                if (rolesState.isLoading) {
                                  return const _RoleSkeletonLoader();
                                }

                                // Show error message if failed
                                if (rolesState.requestStatus.isFailure) {
                                  return _RoleErrorMessage(
                                    errorMessage: rolesState.errorMessage,
                                    textTheme: textTheme,
                                  );
                                }

                                // Show available roles
                                final List<UserRole> availableRoles =
                                    rolesState.roles.isNotEmpty
                                    ? rolesState.roles
                                    : <UserRole>[
                                        const UserRole(
                                          value: 'specialist',
                                          name: 'specialist',
                                        ),
                                      ];

                                // let cubit decide whether to auto-select a role
                                // based on available roles and premium status
                                context
                                    .read<RoleEditingCubit>()
                                    .handleAvailableRoles(
                                      availableRoles,
                                      hasPremium,
                                    );

                                return BlocBuilder<
                                  RoleEditingCubit,
                                  RoleEditingState
                                >(
                                  buildWhen:
                                      (
                                        RoleEditingState previous,
                                        RoleEditingState current,
                                      ) =>
                                          previous.selectedRoles !=
                                              current.selectedRoles ||
                                          previous.requestStatus !=
                                              current.requestStatus,
                                  builder:
                                      (
                                        BuildContext context,
                                        RoleEditingState state,
                                      ) => Column(
                                        children: availableRoles.map((
                                          UserRole role,
                                        ) {
                                          final bool isSelected = state
                                              .selectedRoles
                                              .any(
                                                (UserRole r) =>
                                                    r.value == role.value,
                                              );
                                          final bool isLastSelectedRole =
                                              isSelected &&
                                              state.selectedRoles.length == 1;

                                          return _RoleCard(
                                            role: role,
                                            isSelected: isSelected,
                                            isLastSelectedRole:
                                                isLastSelectedRole,
                                            isLoading:
                                                state.requestStatus.isLoading,
                                            textTheme: textTheme,
                                            onTap: () {
                                              if (!isLastSelectedRole) {
                                                PremiumHelper.wrapMethodWithPremium(
                                                  () {
                                                    context
                                                        .read<
                                                          RoleEditingCubit
                                                        >()
                                                        .toggleRole(role);
                                                  },
                                                  context: context,
                                                );
                                              }
                                            },
                                          );
                                        }).toList(),
                                      ),
                                );
                              },
                        ),
                      ],
                    ),
                  ),
                ),

                // Save button
                BlocBuilder<RoleEditingCubit, RoleEditingState>(
                  builder: (BuildContext context, RoleEditingState state) =>
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: appColors.shadow,
                              blurRadius: 10,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: IndicatorButton(
                          text: LocaleKeys.save.tr(),
                          isLoading: state.requestStatus.isLoading,
                          onPressed: state.hasChanges
                              ? () {
                                  if (pickOnly) {
                                    // Return selected roles immediately without saving to server
                                    final User updated =
                                        (state.specialist ?? kNullUser)
                                            .copyWith(
                                              roles: state.selectedRoles,
                                            );
                                    onRoleUpdated?.call(updated);
                                    appRouter.maybePop();
                                  } else {
                                    context
                                        .read<RoleEditingCubit>()
                                        .saveRoles();
                                  }
                                }
                              : () {},
                        ),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Skeleton loader shown while roles are being fetched.
class _RoleSkeletonLoader extends StatelessWidget {
  const _RoleSkeletonLoader();

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = context.appColors;

    return Skeletonizer(
      enabled: true,
      child: Column(
        children: List<Widget>.generate(
          3,
          (int index) => Container(
            margin: const EdgeInsets.only(bottom: 12.0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: appColors.surfaceContainerHigh,
              border: Border.all(color: appColors.inputBorder),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: appColors.inputBorder,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.person, color: appColors.surface),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        height: 16,
                        width: 120,
                        decoration: BoxDecoration(
                          color: appColors.inputBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: 200,
                        decoration: BoxDecoration(
                          color: appColors.inputBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Error message shown when role fetching fails.
class _RoleErrorMessage extends StatelessWidget {
  const _RoleErrorMessage({
    required this.errorMessage,
    required this.textTheme,
  });

  final String? errorMessage;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = context.appColors;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        errorMessage ?? LocaleKeys.error.tr(),
        style: textTheme.bodyMedium?.copyWith(color: appColors.error),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Individual role selection card.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.isSelected,
    required this.isLastSelectedRole,
    required this.isLoading,
    required this.textTheme,
    required this.onTap,
  });

  final UserRole role;
  final bool isSelected;
  final bool isLastSelectedRole;
  final bool isLoading;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = context.appColors;
    final String roleTitle = role.name;
    final String? roleDescription = _getRoleDescription(role, context);
    final IconData roleIcon = role.icon ?? _getRoleIcon(role);

    return AnimatedScale(
      scale: isSelected ? 1.0 : 0.98,
      duration: kFastAnimationDuration,
      curve: Curves.easeInOut,
      child: AnimatedContainer(
        duration: kFastAnimationDuration,
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12.0),
        child: InkWell(
          onTap: (isLoading || isLastSelectedRole) ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: kFastAnimationDuration,
            curve: Curves.easeInOut,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? appColors.primaryContainerMuted
                  : appColors.surfaceContainerHigh,
              border: Border.all(
                color: isSelected ? appColors.primary : appColors.inputBorder,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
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
              spacing: 16,
              children: <Widget>[
                // Icon
                AnimatedContainer(
                  duration: kFastAnimationDuration,
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? appColors.primary
                        : appColors.inputBorder,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AnimatedSwitcher(
                    duration: kFastAnimationDuration,
                    child: Icon(
                      roleIcon,
                      key: ValueKey<String>('$role-$isSelected'),
                      color: isSelected
                          ? appColors.surface
                          : appColors.onSurfaceSecondary,
                      size: 24,
                    ),
                  ),
                ),

                // Title and description
                Expanded(
                  child: Column(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AnimatedDefaultTextStyle(
                        duration: kFastAnimationDuration,
                        style:
                            textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? appColors.onSurface
                                  : appColors.onSurfaceSecondary,
                            ) ??
                            const TextStyle(),
                        child: Text(roleTitle),
                      ),
                      if (roleDescription.isNotBlank)
                        Text(
                          roleDescription ?? '',
                          style: textTheme.bodyMedium?.copyWith(
                            color: appColors.onSurfaceHint,
                          ),
                        ),
                    ],
                  ),
                ),

                // Selection indicator
                AnimatedSwitcher(
                  duration: kFastAnimationDuration,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) =>
                          ScaleTransition(scale: animation, child: child),
                  child: isSelected
                      ? Icon(
                          Icons.check_circle,
                          key: const ValueKey<bool>(true),
                          color: appColors.primary,
                          size: 24,
                        )
                      : Container(
                          key: const ValueKey<bool>(false),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: appColors.onSurfaceSecondary,
                              width: 2,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _getRoleDescription(UserRole role, BuildContext context) {
    if (role.description.isNotBlank) {
      return role.description;
    }

    // Try to get description from remote config
    final String? remoteDescription = UIElements.remote.getRoleDescription(
      role.value,
      context.locale.languageCode,
    );

    if (remoteDescription != null && remoteDescription.isNotEmpty) {
      return remoteDescription;
    }

    return null;
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role.value) {
      case 'specialist':
        return Icons.person;
      case 'admin':
        return Icons.workspace_premium;
      case 'appointments-manager':
        return Icons.calendar_today;
      case 'purchases-manager':
        return Icons.shopping_cart;
      default:
        return Icons.person;
    }
  }
}
