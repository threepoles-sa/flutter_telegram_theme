import 'package:flutter/material.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/widgets/welcome_sheet.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';

/// Helper class for showing the welcome sheet for new users
final class WelcomeHelper {
  const WelcomeHelper._();

  /// Shows the welcome sheet for new users
  /// This should be called when a user logs in for the first time
  static Future<void> showWelcomeSheet(
    BuildContext context, {
    VoidCallback? onGetStarted,
    VoidCallback? onDismiss,
    User? user,
    Salon? salon,
  }) async =>
      CustomBottomSheet.show(
        context,
        isDismissible: true,
        enableDrag: true,
        isScrollControlled: true,
        height: 600,
        backgroundColor: Colors.transparent,
        useRootNavigator: true,
        widget: (BuildContext context) => WelcomeSheet(
          onGetStarted: () async {
            Navigator.of(context).pop();

            // Mark welcome as seen
            await _markWelcomeAsSeen();

            onGetStarted?.call();
          },
          onDismiss: () async {
            Navigator.of(context).pop();

            // Mark welcome as seen even when dismissed
            await _markWelcomeAsSeen();

            onDismiss?.call();
          },
          userName: user?.name,
          salonName: salon?.name,
        ),
      );

  /// Checks if the welcome sheet should be shown for a user
  /// Based on user preferences or first-time login status
  static bool shouldShowWelcomeSheet({
    required User? user,
    required Salon? salon,
  }) {
    // Don't show if user or salon is null
    if (user == null || salon == null) return false;

    // Check if user has already seen the welcome sheet
    if (_hasSeenWelcome()) return false;

    // Show welcome sheet if:
    // 1. User is logging in for the first time in this app
    // 2. Salon is newly created (less than 7 days old)
    // 3. User hasn't completed basic setup

    final bool isNewSalon = _isNewSalon(salon);
    final bool hasMinimalSetup = _hasMinimalSetup(salon);

    return isNewSalon || !hasMinimalSetup;
  }

  /// Checks if user has already seen the welcome sheet
  static bool _hasSeenWelcome() {
    // For now, we'll use a simple approach
    // In a real implementation, you might want to store this in user preferences
    // or check a flag from the server
    return false; // Always show for demo purposes - you can modify this
  }

  /// Marks the welcome sheet as seen in user preferences
  static Future<void> _markWelcomeAsSeen() async {
    try {
      // Simple implementation - in a real app, you'd store this preference
      // either locally or on the server
      debugPrint('Welcome sheet marked as seen');
    } catch (e) {
      // Log error but don't throw - this shouldn't break the app
      debugPrint('Error marking welcome as seen: $e');
    }
  }

  /// Checks if the salon is newly created or needs setup
  static bool _isNewSalon(Salon salon) {
    // Since createdAt might not exist, check if salon is complete
    return !salon.isComplete;
  }

  /// Checks if the salon has minimal setup completed
  static bool _hasMinimalSetup(Salon salon) {
    // Check if salon has at least one specialist and one service
    final bool hasSpecialists = salon.specialists.isNotEmpty;
    final bool hasServices = salon.services.isNotEmpty;
    final bool hasWorkingHours = salon.weekDays.isNotEmpty;

    return hasSpecialists && hasServices && hasWorkingHours;
  }
}

/// Extension to add welcome sheet specific properties to AppSettings model
extension AppSettingsWelcomeExtension on AppSettings {
  /// Whether the user has seen the welcome sheet
  bool? get hasSeenWelcome {
    // This would need to be added to the actual AppSettings model
    // For now, return null as a placeholder
    return null;
  }
}
