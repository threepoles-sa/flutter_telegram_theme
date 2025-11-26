import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/cubit/specialist_editing_cubit.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/widgets/custom_tooltip.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// A widget that displays role selection cards for team member editing.
///
/// This widget is only shown if the user has the [PermissionKey.manageTeamRoles] permission.
/// It displays available roles fetched from [AvailableRolesCubit] and allows
/// selecting a role for the team member being edited.
class RoleSelectionSection extends StatelessWidget {
  const RoleSelectionSection({
    super.key,
    this.itemPadding = const EdgeInsets.symmetric(vertical: 8),
  });

  /// Padding applied to the section container.
  final EdgeInsets itemPadding;

  @override
  Widget build(BuildContext context) {
    // Check if user has permission to manage team roles
    final bool canManageRoles = PermissionHelper.hasPermission(
      PermissionKey.manageTeamRoles,
    );

    // If user doesn't have permission, don't show the role selection
    if (!canManageRoles) {
      return const SizedBox.shrink();
    }

    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: itemPadding,
      child: BlocBuilder<SpecialistEditingCubit, SpecialistEditingState>(
        buildWhen:
            (SpecialistEditingState previous, SpecialistEditingState current) =>
                previous.requestStatus != current.requestStatus ||
                previous.selectedRole != current.selectedRole,
        builder: (BuildContext context, SpecialistEditingState state) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Role label with tooltip
            _RoleLabelRow(textTheme: textTheme),

            // Role selection cards with loading state
            BlocBuilder<AvailableRolesCubit, AvailableRolesState>(
              builder: (BuildContext context, AvailableRolesState rolesState) {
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
                    : <UserRole>[UserRole.specialist];

                return _RoleCardsList(
                  availableRoles: availableRoles,
                  selectedRole: state.selectedRole,
                  isLoading: state.requestStatus.isLoading,
                  textTheme: textTheme,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Label row with title and tooltip for role selection.
class _RoleLabelRow extends StatelessWidget {
  const _RoleLabelRow({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0),
      child: Row(
        children: <Widget>[
          Text(
            LocaleKeys.team_member_role.tr(),
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
          CustomTooltip(
            message: LocaleKeys.supervisor_permission_list_hint_team.tr(),
            showDuration: const Duration(seconds: 30),
          ),
        ],
      ),
    );
}

/// Skeleton loader shown while roles are being fetched.
class _RoleSkeletonLoader extends StatelessWidget {
  const _RoleSkeletonLoader();

  @override
  Widget build(BuildContext context) => Skeletonizer(
      enabled: true,
      child: Column(
        children: List<Widget>.generate(
          3,
          (int index) => Container(
            margin: const EdgeInsets.only(bottom: 12.0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kWhiteColor100,
              border: Border.all(color: kWhiteColor300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kWhiteColor300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.person, color: kWhiteColor),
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
                          color: kWhiteColor300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: 200,
                        decoration: BoxDecoration(
                          color: kWhiteColor300,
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

/// Error message shown when role fetching fails.
class _RoleErrorMessage extends StatelessWidget {
  const _RoleErrorMessage({
    required this.errorMessage,
    required this.textTheme,
  });

  final String? errorMessage;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        errorMessage ?? LocaleKeys.error.tr(),
        style: textTheme.bodyMedium?.copyWith(color: Colors.red),
        textAlign: TextAlign.center,
      ),
    );
}

/// List of role selection cards.
class _RoleCardsList extends StatelessWidget {
  const _RoleCardsList({
    required this.availableRoles,
    required this.selectedRole,
    required this.isLoading,
    required this.textTheme,
  });

  final List<UserRole> availableRoles;
  final UserRole selectedRole;
  final bool isLoading;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) => Column(
      children: availableRoles.map((UserRole role) {
        final bool isSelected = selectedRole == role;
        return _RoleCard(
          role: role,
          isSelected: isSelected,
          isLoading: isLoading,
          textTheme: textTheme,
        );
      }).toList(),
    );
}

/// Individual role selection card.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.isSelected,
    required this.isLoading,
    required this.textTheme,
  });

  final UserRole role;
  final bool isSelected;
  final bool isLoading;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final String roleTitle = _getRoleTitle(role);
    final String roleDescription = _getRoleDescription(role);
    final IconData roleIcon = _getRoleIcon(role);

    return AnimatedScale(
      scale: isSelected ? 1.0 : 0.98,
      duration: kFastAnimationDuration,
      curve: Curves.easeInOut,
      child: AnimatedContainer(
        duration: kFastAnimationDuration,
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12.0),
        child: InkWell(
          onTap: isLoading
              ? null
              : () {
                  PremiumHelper.wrapMethodWithPremium(() {
                    context.read<SpecialistEditingCubit>().changeRole(role);
                  }, context: context);
                },
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: kFastAnimationDuration,
            curve: Curves.easeInOut,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? kPrimaryColor.withOpacity(0.1)
                  : kWhiteColor100,
              border: Border.all(
                color: isSelected ? kPrimaryColor : kWhiteColor300,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: isSelected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: kPrimaryColor.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: <Widget>[
                // Icon
                _RoleIcon(
                  roleIcon: roleIcon,
                  isSelected: isSelected,
                  role: role,
                ),
                const Gap(16),

                // Title and description
                Expanded(
                  child: _RoleTextContent(
                    roleTitle: roleTitle,
                    roleDescription: roleDescription,
                    isSelected: isSelected,
                    textTheme: textTheme,
                  ),
                ),

                // Selection indicator
                _SelectionIndicator(isSelected: isSelected),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getRoleTitle(UserRole role) {
    switch (role) {
      case UserRole.specialist:
        return LocaleKeys.specialist.tr();
      case UserRole.supervisor:
        return LocaleKeys.supervisor.tr();
      case UserRole.appointmentsManager:
        return LocaleKeys.appointments_manager.tr();
      case UserRole.purchasesManager:
        return LocaleKeys.purchases_manager.tr();
      default:
        return LocaleKeys.specialist.tr();
    }
  }

  String _getRoleDescription(UserRole role) {
    switch (role) {
      case UserRole.specialist:
        return LocaleKeys.specialist_role_description.tr();
      case UserRole.supervisor:
        return LocaleKeys.supervisor_tooltip.tr();
      case UserRole.appointmentsManager:
        return LocaleKeys.appointments_manager_tooltip.tr();
      case UserRole.purchasesManager:
        return LocaleKeys.purchases_manager_tooltip.tr();
      default:
        return LocaleKeys.specialist_role_description.tr();
    }
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.specialist:
        return Icons.person;
      case UserRole.supervisor:
        return Icons.workspace_premium;
      case UserRole.appointmentsManager:
        return Icons.calendar_today;
      case UserRole.purchasesManager:
        return Icons.shopping_cart;
      default:
        return Icons.person;
    }
  }
}

/// Animated icon container for role card.
class _RoleIcon extends StatelessWidget {
  const _RoleIcon({
    required this.roleIcon,
    required this.isSelected,
    required this.role,
  });

  final IconData roleIcon;
  final bool isSelected;
  final UserRole role;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
      duration: kFastAnimationDuration,
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected ? kPrimaryColor : kWhiteColor300,
        borderRadius: BorderRadius.circular(8),
      ),
      child: AnimatedSwitcher(
        duration: kFastAnimationDuration,
        child: Icon(
          roleIcon,
          key: ValueKey<String>('$role-$isSelected'),
          color: isSelected ? kWhiteColor : kGrayColor500,
          size: 24,
        ),
      ),
    );
}

/// Text content (title and description) for role card.
class _RoleTextContent extends StatelessWidget {
  const _RoleTextContent({
    required this.roleTitle,
    required this.roleDescription,
    required this.isSelected,
    required this.textTheme,
  });

  final String roleTitle;
  final String roleDescription;
  final bool isSelected;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) => Column(
      spacing: 4,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AnimatedDefaultTextStyle(
          duration: kFastAnimationDuration,
          style:
              textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: isSelected ? kPrimaryColor : kBlackColor,
              ) ??
              const TextStyle(),
          child: Text(roleTitle),
        ),
        Text(
          roleDescription,
          style: textTheme.bodyMedium?.copyWith(color: kDarkWhiteColor500),
        ),
      ],
    );
}

/// Selection indicator (checkmark or empty circle).
class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: kFastAnimationDuration,
      transitionBuilder: (Widget child, Animation<double> animation) =>
          ScaleTransition(scale: animation, child: child),
      child: isSelected
          ? const Icon(
              Icons.check_circle,
              key: ValueKey<bool>(true),
              color: kPrimaryColor,
              size: 24,
            )
          : Container(
              key: const ValueKey<bool>(false),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: kWhiteColor300, width: 2),
              ),
            ),
    );
}
