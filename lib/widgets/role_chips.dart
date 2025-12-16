import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/user_role.dart';

/// Reusable widget to display a list of role chips for a specialist/user.
class RoleChips extends StatelessWidget {
  const RoleChips({
    required this.roles,
    super.key,
    this.spacing = 6.0,
    this.runSpacing = 6.0,
  });

  final List<UserRole> roles;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (roles.isEmpty) {
      return Text(
        '—',
        style: textTheme.titleMedium?.copyWith(
          color: kDarkWhiteColor500,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    final AvailableRolesCubit? availableRolesCubit =
        GetIt.I.isRegistered<AvailableRolesCubit>()
        ? GetIt.I<AvailableRolesCubit>()
        : null;

    final List<Widget> roleChips = roles.map((UserRole role) {
      final UserRole? matchedRole = availableRolesCubit?.getRoleByName(
        role.value,
      );
      final String roleName =
          matchedRole?.name ??
          (role.isAdmin
              ? LocaleKeys.owner.tr()
              : role.isSpecialist
              ? LocaleKeys.specialist.tr()
              : LocaleKeys.supervisor.tr());

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: kPrimaryColor.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kPrimaryColor),
        ),
        child: Text(
          roleName,
          style: textTheme.bodySmall?.copyWith(color: kBlackColor),
        ),
      );
    }).toList();

    return Wrap(spacing: spacing, runSpacing: runSpacing, children: roleChips);
  }
}
