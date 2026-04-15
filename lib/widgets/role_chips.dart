import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/user_role.dart';

/// Reusable widget to display a list of role chips for a specialist/user.
class RoleChips extends StatefulWidget {
  const RoleChips({
    required this.roles,
    super.key,
    this.spacing = 6.0,
    this.runSpacing = 6.0,
    this.maxVisible,
    this.textOnly = false,
    this.textStyle,
    this.placeholder,
  });

  /// Optional placeholder widget to show when there are no roles to display.
  /// If null, a default em dash text is shown.
  final Widget? placeholder;

  final List<UserRole> roles;
  final double spacing;
  final double runSpacing;

  /// Maximum number of visible chips. When null or >= roles.length, all are shown.
  /// When smaller, an overflow chip like "+3" will be shown.
  final int? maxVisible;

  /// Render chips as plain text (no background/gradient/border) when true.
  final bool textOnly;

  /// Optional text style for the chip label (applies to both inline chips and overflow).
  final TextStyle? textStyle;

  @override
  State<RoleChips> createState() => _RoleChipsState();
}

class _RoleChipsState extends State<RoleChips> {
  late List<String> _roleNames;
  AvailableRolesCubit? _availableRolesCubit;

  @override
  void initState() {
    super.initState();
    _availableRolesCubit = GetIt.I.isRegistered<AvailableRolesCubit>()
        ? GetIt.I<AvailableRolesCubit>()
        : null;
    _computeRoleNames();
  }

  @override
  void didUpdateWidget(covariant RoleChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_rolesEqual(oldWidget.roles, widget.roles)) {
      // only recompute when roles change
      _computeRoleNames();
    }
  }

  bool _rolesEqual(List<UserRole> a, List<UserRole> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].value != b[i].value) return false;
    }
    return true;
  }

  void _computeRoleNames() {
    _roleNames = widget.roles
        .map((UserRole role) {
          final UserRole? matchedRole = _availableRolesCubit?.getRoleByName(
            role.value,
          );
          final String roleName =
              matchedRole?.name ??
              (role.isAdmin
                  ? LocaleKeys.owner.tr()
                  : role.isSpecialist
                  ? LocaleKeys.specialist.tr()
                  : LocaleKeys.supervisor.tr());
          return roleName;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final TextStyle baseTextStyle = textTheme.bodySmall ?? const TextStyle();

    if (_roleNames.isEmpty) {
      return widget.placeholder ??
          Text(
            '—',
            style: textTheme.titleMedium?.copyWith(
              color: context.appColors.surfaceContainerHigh,
              fontWeight: FontWeight.w400,
            ),
          );
    }

    // When textOnly is requested, show a comma-separated list like "Role1, Role2"
    if (widget.textOnly) {
      final String joined = _roleNames.join(', ');
      return Text(
        joined,
        style: baseTextStyle
            .copyWith(fontWeight: FontWeight.w600)
            .merge(widget.textStyle),
      );
    }

    // Build visible chips and optional overflow chip
    final int total = _roleNames.length;
    final int visible = (widget.maxVisible != null && widget.maxVisible! >= 0)
        ? widget.maxVisible!.clamp(0, total)
        : total;

    final List<Widget> children = <Widget>[];

    for (int index = 0; index < visible; index++) {
      final String roleName = _roleNames[index];
      final UserRole? matchedRole = widget.roles.length > index
          ? _availableRolesCubit?.getRoleByName(widget.roles[index].value)
          : null;
      final Color baseColor = matchedRole?.color ?? kPrimaryColor;
      final Color backgroundColor = baseColor.withAlpha(180);
      final Color borderColor = baseColor;
      final Color textColor = baseColor.computeLuminance() > 0.5
          ? kBlackColor
          : kWhiteColor;

      Widget chipChild;
      if (widget.textOnly) {
        chipChild = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Text(
            roleName,
            style: baseTextStyle
                .copyWith(color: textColor, fontWeight: FontWeight.w600)
                .merge(widget.textStyle),
          ),
        );
      } else {
        chipChild = Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[backgroundColor, baseColor.withAlpha(140)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor.withAlpha(200), width: 1.5),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: baseColor.withAlpha(40),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (matchedRole?.icon != null) ...<Widget>[
                Icon(
                  matchedRole!.icon,
                  size: 14,
                  color: textColor.withAlpha(230),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                roleName,
                style: baseTextStyle
                    .copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    )
                    .merge(widget.textStyle),
              ),
            ],
          ),
        );
      }

      children.add(
        TweenAnimationBuilder<double>(
          duration: kAnimationDuration,
          curve: Curves.easeOutCubic,
          tween: Tween<double>(begin: 0.0, end: 1.0),
          builder: (BuildContext context, double value, Widget? child) =>
              Transform.scale(
                scale: 0.85 + (0.15 * value),
                child: Opacity(opacity: value, child: child),
              ),
          child: chipChild,
        ),
      );
    }

    if (visible < total) {
      final int overflow = total - visible;
      final Color overflowBase = kPrimaryColor;
      final Color overflowBg = overflowBase.withAlpha(200);
      final Color overflowText = overflowBase.computeLuminance() > 0.5
          ? kBlackColor
          : kWhiteColor;

      final Widget overflowChild = widget.textOnly
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                '+$overflow',
                style: baseTextStyle
                    .copyWith(color: overflowText, fontWeight: FontWeight.w600)
                    .merge(widget.textStyle),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[overflowBg, overflowBase.withAlpha(140)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: overflowBase.withAlpha(200),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: overflowBase.withAlpha(30),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                '+$overflow',
                style: baseTextStyle
                    .copyWith(color: overflowText, fontWeight: FontWeight.w600)
                    .merge(widget.textStyle),
              ),
            );

      children.add(
        TweenAnimationBuilder<double>(
          duration: kAnimationDuration,
          curve: Curves.easeOutCubic,
          tween: Tween<double>(begin: 0.0, end: 1.0),
          builder: (BuildContext context, double value, Widget? child) =>
              Transform.scale(
                scale: 0.85 + (0.15 * value),
                child: Opacity(opacity: value, child: child),
              ),
          child: overflowChild,
        ),
      );
    }

    return Wrap(
      spacing: widget.spacing,
      runSpacing: widget.runSpacing,
      children: children,
    );
  }
}
