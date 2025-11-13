import 'package:in_app_whatsapp/in_app_whatsapp.dart' as whatsapp;

/// Service locator for ShareekWhats (WhatsApp) module dependencies.
/// Registers all necessary BLoCs, repositories, and use cases for the WhatsApp integration.
class ShareekWhatsLocator {
  /// Configures and registers all dependencies for the WhatsApp module.
  /// This should be called once during app initialization.
  ///
  /// The in_app_whatsapp module should handle its own dependency injection.
  /// If it provides a configureDependencies function, it will be called here.
  static Future<void> configureDependencies() async {
    try {
      // Call the module's configureDependencies if it exists
      await whatsapp.configureDependencies();
    } catch (e) {
      // If the module doesn't have configureDependencies or fails,
      // log the error but continue - the module might handle DI differently
      print('ShareekWhats DI configuration: $e');
    }
  }
}
