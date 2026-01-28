// import 'package:flutter/material.dart';
// import 'package:in_app_whatsapp/in_app_whatsapp_config.dart';
// import 'package:module_config/module_config.dart';
// import 'package:salon_template/constants/env.dart';
// import 'package:salon_template/services/module_config/shareek_analytics_service.dart';
// import 'package:salon_template/services/module_config/shareek_app_router.dart';
// import 'package:salon_template/services/module_config/shareek_bottom_sheet_service.dart';
// import 'package:salon_template/services/module_config/shareek_dialog_service.dart';
// import 'package:salon_template/services/module_config/shareek_localization_service.dart';
// import 'package:salon_template/services/module_config/shareek_snackbar_service.dart';
// import 'package:salon_template/services/module_config/shareek_store_data_service.dart';

// /// Factory for creating ModuleConfig with ShareekMobile implementations
// class ShareekModuleConfigFactory {
//   /// Create a ModuleConfig instance with all ShareekMobile service implementations
//   ///
//   /// [context] is required for context-dependent services (router, snackbar, bottom sheet, dialog)
//   static ModuleConfig create(BuildContext context) => InAppWhatsappConfig(
//     router: ShareekAppRouter(context),
//     snackbar: ShareekSnackbarService(context),
//     bottomSheet: ShareekBottomSheetService(context),
//     dialog: ShareekDialogService(context),
//     localization: ShareekLocalizationService(),
//     analytics: ShareekAnalyticsService(),
//     storage: ShareekStoreDataService(),
//     googleMapsApiKey: Env.googleMapsApiKey,
//   );
// }
