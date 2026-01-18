// import 'package:flutter/material.dart';
// import 'package:in_app_whatsapp/in_app_whatsapp.dart' as whatsapp;
// import 'package:module_config/module_config.dart';
// import 'package:salon_template/services/module_config/shareek_module_config_factory.dart';

// /// Service locator for ShareekWhats (WhatsApp) module dependencies.
// /// Registers all necessary BLoCs, repositories, and use cases for the WhatsApp integration.
// class ShareekWhatsLocator {
//   static bool _isModuleConfigInitialized = false;

//   /// Initialize ModuleConfig with context if not already initialized.
//   /// This is safe to call multiple times.
//   static void _ensureModuleConfigInitialized(BuildContext context) {
//     if (!_isModuleConfigInitialized) {
//       Module.init(ShareekModuleConfigFactory.create(context));
//       _isModuleConfigInitialized = true;
//     }
//   }

//   /// Configures and registers all dependencies for the WhatsApp module.
//   /// This should be called once during app initialization.
//   ///
//   /// [context] is required to initialize context-dependent services in ModuleConfig.
//   ///
//   /// The in_app_whatsapp module should handle its own dependency injection.
//   /// If it provides a configureDependencies function, it will be called here.
//   static Future<void> configureDependencies(BuildContext context) async {
//     try {
//       // Initialize ModuleConfig with ShareekMobile implementations
//       _ensureModuleConfigInitialized(context);

//       // Call the module's configureDependencies if it exists
//       await whatsapp.configureDependencies();
//     } catch (e) {
//       // If the module doesn't have configureDependencies or fails,
//       // log the error but continue - the module might handle DI differently
//       print('ShareekWhats DI configuration: $e');
//     }
//   }
// }
