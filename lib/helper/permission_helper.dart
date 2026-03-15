import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/permission.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';

export 'package:sharik_app_core/data/models/permission.dart';

/// Helper class for centralized permission checking throughout the app
class PermissionHelper {
  static final AppServices _appServices = GetIt.I<AppServices>();

  /// Current installed app version — set early at startup (e.g. from PackageInfo).
  static String? _cachedAppVersion;
  static String? get currentAppVersion => _cachedAppVersion;
  static set currentAppVersion(String? version) => _cachedAppVersion = version;

  /// Get current user
  static User? get currentUser => _appServices.user;

  /// Get current salon
  static Salon? get currentSalon => _appServices.salon;

  /// Check if user has a specific permission
  /// If [permissionOrKey] is a PermissionKey or String representing the permission.
  /// If [hasRoles] is provided, user must have at least one of the roles.
  /// If [notHasRoles] is provided, user must not have any of the roles.
  static bool hasPermission(
    Object? permissionOrKey, {
    List<UserRole>? hasRoles,
    List<UserRole>? notHasRoles,
  }) {
    final User? user = currentUser;
    if (user == null) {
      return false;
    }

    // Role-based gating (optional): if caller provided role constraints,
    // enforce them in addition to the permission check.
    final List<UserRole> userRoles = user.roles;
    if (hasRoles != null && !userRoles.any((role) => hasRoles.contains(role))) {
      return false;
    }
    if (notHasRoles != null &&
        userRoles.any((role) => notHasRoles.contains(role))) {
      return false;
    }

    if (permissionOrKey is PermissionKey) {
      return user.permissions.contains(permissionOrKey);
    } else if (permissionOrKey is String) {
      return user.hasPermission(permissionOrKey);
    }
    return false;
  }

  /// Check if user has any of the provided permissions
  static bool hasAnyPermission(Iterable<Object?> permissionOrKeys) {
    final User? user = currentUser;
    if (user == null) {
      return false;
    }

    for (final Object? permission in permissionOrKeys) {
      if (hasPermission(permission)) {
        return true;
      }
    }
    return false;
  }

  /// Check if user has all of the provided permissions
  static bool hasAllPermissions(Iterable<Object?> permissionOrKeys) {
    final User? user = currentUser;
    if (user == null) {
      return false;
    }

    for (final Object? permission in permissionOrKeys) {
      if (!hasPermission(permission)) {
        return false;
      }
    }
    return true;
  }

  /// Check if user has permission or show error dialog
  static bool checkPermissionWithDialog({
    required BuildContext context,
    required Object? permissionOrKey,
    String? message,
  }) {
    if (hasPermission(permissionOrKey)) {
      return true;
    }

    if (context.mounted) {
      _showPermissionDeniedDialog(context, message);
    }
    return false;
  }

  /// Check if user has any permission or show error dialog
  static bool checkAnyPermissionWithDialog({
    required BuildContext context,
    required Iterable<Object?> permissionOrKeys,
    String? message,
  }) {
    if (hasAnyPermission(permissionOrKeys)) {
      return true;
    }

    if (context.mounted) {
      _showPermissionDeniedDialog(context, message);
    }
    return false;
  }

  /// Wrap a widget based on permission - returns SizedBox.shrink() if no permission
  static Widget wrapWithPermission({
    required Widget child,
    required Object? permissionOrKey,
    Widget? fallback,
  }) {
    if (hasPermission(permissionOrKey)) {
      return child;
    }
    return fallback ?? const SizedBox.shrink();
  }

  /// Wrap a widget based on any permission - returns SizedBox.shrink() if no permission
  static Widget wrapWithAnyPermission({
    required Widget child,
    required Iterable<Object?> permissionOrKeys,
    Widget? fallback,
  }) {
    if (hasAnyPermission(permissionOrKeys)) {
      return child;
    }
    return fallback ?? const SizedBox.shrink();
  }

  /// Execute callback if user has permission
  static void executeWithPermission({
    required BuildContext context,
    required Object? permissionOrKey,
    required VoidCallback onAllowed,
    VoidCallback? onDenied,
    String? deniedMessage,
  }) {
    if (hasPermission(permissionOrKey)) {
      onAllowed();
    } else {
      if (onDenied != null) {
        onDenied();
      } else if (context.mounted) {
        _showPermissionDeniedDialog(context, deniedMessage);
      }
    }
  }

  /// Execute callback if user has any permission
  static void executeWithAnyPermission({
    required BuildContext context,
    required Iterable<Object?> permissionOrKeys,
    required VoidCallback onAllowed,
    VoidCallback? onDenied,
    String? deniedMessage,
  }) {
    if (hasAnyPermission(permissionOrKeys)) {
      onAllowed();
    } else {
      if (onDenied != null) {
        onDenied();
      } else if (context.mounted) {
        _showPermissionDeniedDialog(context, deniedMessage);
      }
    }
  }

  /// Get permissions for a specific category
  static List<PermissionKey> getPermissionsForCategory(String category) {
    final User? user = currentUser;
    if (user == null) {
      return <PermissionKey>[];
    }
    return user.permissionsForCategory(category);
  }

  /// Get all user permissions grouped by category
  static Map<String, List<PermissionKey>> getAllPermissionsByCategory() {
    final User? user = currentUser;
    if (user == null) {
      return <String, List<PermissionKey>>{};
    }
    return user.permissionsByCategory;
  }

  /// Check if user is admin (has full access)
  static bool get isAdmin => currentUser?.roles.any((r) => r.isAdmin) ?? false;

  /// Check if user is specialist
  static bool get isSpecialist =>
      currentUser?.roles.any((r) => r.isSpecialist) ?? false;

  /// Check if user is supervisor
  static bool get isSupervisor =>
      currentUser?.roles.any((r) => r.isSupervisor) ?? false;

  /// Show permission denied dialog
  static void _showPermissionDeniedDialog(
    BuildContext context,
    String? customMessage,
  ) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Permission Denied'),
        content: Text(
          customMessage ?? 'You do not have permission to perform this action.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ===== Appointments Permissions =====
  static bool get canCreateAppointment =>
      hasPermission(PermissionKey.createAppointment);

  static bool get canDeleteAppointment =>
      hasPermission(PermissionKey.cancelAppointment);

  // ===== Purchases Permissions =====
  static bool get canViewPurchases => hasAnyPermission(<Object>[
    PermissionKey.viewPurchases,
    PermissionKey.viewAllPurchases,
  ]);

  static bool get canCreatePurchase =>
      hasPermission(PermissionKey.createPurchase);

  static bool get canCancelPurchase =>
      hasPermission(PermissionKey.cancelPurchase);

  // ===== Reports Permissions =====
  static bool get canViewGeneralReports =>
      hasPermission(PermissionKey.viewGeneralReports);

  static bool get canViewFinancialReports =>
      hasPermission(PermissionKey.viewFinancialReports);

  static bool get canViewPurchaseReports =>
      hasPermission(PermissionKey.viewPurchaseReports);

  static bool get canViewTeamReports =>
      hasPermission(PermissionKey.viewTeamReports);

  // ===== Services Permissions =====
  static bool get canViewServices => hasPermission(PermissionKey.viewServices);

  static bool get canCreateService =>
      hasPermission(PermissionKey.createService);

  static bool get canEditService => hasPermission(PermissionKey.editService);

  // ===== Settings Permissions =====
  static bool get canEditSalonSettings =>
      hasPermission(PermissionKey.editSalonSettings);

  static bool get canManageSubscription =>
      hasPermission(PermissionKey.manageSubscription);
}
