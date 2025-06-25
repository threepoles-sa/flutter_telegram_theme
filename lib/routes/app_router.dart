import 'package:auto_route/auto_route.dart';
import 'package:collection/equality.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:salon_template/modules/app/intro_view.dart';
import 'package:salon_template/modules/authentication/login/login_view.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/modules/authentication/register/register_view.dart';
import 'package:salon_template/modules/authentication/update_phone_number/update_phone_number_view.dart';
import 'package:salon_template/modules/base_view/base_view.dart';
import 'package:salon_template/modules/lists/lists_view.dart';
import 'package:salon_template/modules/lists/lists_view_base.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/account_information_view.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/app_settings_view.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/opening_hours_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_management_base_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/new_purchase_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/purchase_details/purchase_details_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/services_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/service_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_package_editing/services_package_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/setup_salon_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/specialists_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/financial_history/financial_history_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/new_contract/new_contract_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/new_incentive/new_incentive_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/specialist_details_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/specialist_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/switch_account/switch_account_view.dart';
import 'package:salon_template/modules/navigation_bar/navigation_bar_view.dart';
import 'package:salon_template/modules/new_reservation/new_reservation_view.dart';
import 'package:salon_template/modules/reports/reports_view.dart';
import 'package:salon_template/modules/reservation_confirm/reservation_confirm_view.dart';
import 'package:salon_template/modules/reservation_details/reservation_details_view.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_base_view.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_view.dart';
import 'package:salon_template/modules/salon_settings/salon_settings_view.dart';
import 'package:salon_template/modules/store/store_view.dart';
import 'package:salon_template/modules/suspended/suspended_view.dart';
import 'package:salon_template/modules/terms_conditions/terms_and_conditions_view.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/routes/guards/auth_route_guard.dart';
import 'package:salon_template/routes/guards/check_data_guard.dart';
import 'package:salon_template/routes/guards/new_reservation_guard.dart';
import 'package:salon_template/routes/guards/otp_guard.dart';
import 'package:salon_template/routes/guards/subscription_guard.dart';
import 'package:salon_template/routes/guards/switch_account_guard.dart';
import 'package:salon_template/widgets/place_picker_view.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/data/models/week_day.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => <AutoRoute>[
        AutoRoute(
          page: IntroRoute.page,
          path: DeepLinks.introScreen,
          initial: true,
        ),
        AutoRoute(
          page: SuspendedRoute.page,
          path: DeepLinks.suspendedScreen,
        ),

        // **************************
        // * Authentication Routes  *
        // **************************
        AutoRoute(
          page: LoginRoute.page,
          path: DeepLinks.login,
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),
        AutoRoute(
          page: OtpRoute.page,
          path: DeepLinks.otp,
          keepHistory: false,
          guards: <AutoRouteGuard>[CheckDataGuard(), OtpGuard()],
        ),
        AutoRoute(
          page: UpdatePhoneNumberRoute.page,
        ),
        AutoRoute(
          page: RegisterRoute.page,
          path: DeepLinks.register,
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),
        AutoRoute(
          page: PlacePickerRoute.page,
          path: DeepLinks.placePicker,
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),

        AutoRoute(
          page: TermsAndConditionsRoute.page,
          path: '/${DeepLinks.termsAndConditions}',
        ),

        AutoRoute(
          page: SwitchAccountRoute.page,
          path: '/${DeepLinks.switchAccount}',
          guards: <AutoRouteGuard>[CheckDataGuard(), SwitchAccountGuard()],
        ),

        // **************************
        // * App Routes             *
        // **************************
        AutoRoute(
          restorationId: (RouteMatch route) =>
              '${route.name}-${route.pathParams.get('id')}',
          page: NewReservationRoute.page,
          path: '/${DeepLinks.newReservation}/:id',
          guards: <AutoRouteGuard>[
            CheckDataGuard(),
            AuthRouteGuard(),
            NewReservationGuard(),
            SubscriptionGuard(),
          ],
        ),
        AutoRoute(
          page: BaseRoute.page,
          path: '/',
          guards: <AutoRouteGuard>[
            CheckDataGuard(),
            AuthRouteGuard(),
          ],
          children: <AutoRoute>[
            // New Reservation
            AutoRoute(
              restorationId: (RouteMatch route) =>
                  '${route.name}-${route.pathParams.get('id')}',
              page: NewReservationRoute.page,
              path: '${DeepLinks.newReservation}/:id',
              guards: <AutoRouteGuard>[
                NewReservationGuard(),
                SubscriptionGuard(),
              ],
            ),

            AutoRoute(
              page: NavigationBarRoute.page,
              path: DeepLinks.navigationBar,
              guards: <AutoRouteGuard>[
                CheckDataGuard(),
                AuthRouteGuard(),
              ],
              children: <AutoRoute>[
                // Reservation Management
                AutoRoute(
                  page: ReservationManagementBaseRoute.page,
                  path: DeepLinks.reservationManagement,
                  children: <AutoRoute>[
                    // Main Reservation Management View
                    AutoRoute(
                      page: ReservationManagementRoute.page,
                      initial: true,
                    ),

                    // Confirm Reservation
                    AutoRoute(
                      page: ReservationConfirmRoute.page,
                      path: DeepLinks.reservationConfirm,
                      guards: <AutoRouteGuard>[SubscriptionGuard()],
                    ),
                    // Reservation Details
                    AutoRoute(
                      restorationId: (RouteMatch route) =>
                          '${route.name}-${route.pathParams.get('id')}',
                      page: ReservationDetailsRoute.page,
                      path: '${DeepLinks.reservationDetails}/:id',
                    ),
                  ],
                ),

                // Store
                AutoRoute(
                  page: StoreRoute.page,
                  path: DeepLinks.store,
                ),

                // Reports
                AutoRoute(
                  page: ReportsRoute.page,
                  path: DeepLinks.reports,
                ),

                // Lists
                AutoRoute(
                  page: ListsViewBaseRoute.page,
                  path: DeepLinks.listsBase,
                  children: <AutoRoute>[
                    // Main Lists View
                    AutoRoute(
                      page: ListsRoute.page,
                      initial: true,
                    ),

                    // Account Information
                    AutoRoute(
                      page: AccountInformationRoute.page,
                      path: DeepLinks.accountInformation,
                      guards: <AutoRouteGuard>[
                        CheckDataGuard(),
                        AuthRouteGuard(),
                      ],
                    ),

                    // Purchases Management
                    AutoRoute(
                      page: PurchasesManagementBaseRoute.page,
                      path: DeepLinks.purchasesManagement,
                      children: <AutoRoute>[
                        // Main Purchases Management View
                        AutoRoute(
                          page: PurchasesManagementRoute.page,
                          initial: true,
                        ),
                        AutoRoute(
                          page: NewPurchaseRoute.page,
                          path: DeepLinks.newPurchase,
                          guards: <AutoRouteGuard>[SubscriptionGuard()],
                        ),
                        AutoRoute(
                          restorationId: (RouteMatch route) =>
                              '${route.name}-${route.pathParams.get('id')}',
                          page: PurchaseDetailsRoute.page,
                          path: '${DeepLinks.purchaseDetails}/:id',
                          guards: <AutoRouteGuard>[
                            CheckDataGuard(),
                          ],
                        ),
                      ],
                    ),

                    AutoRoute(
                      page: SetupSalonRoute.page,
                      path: DeepLinks.setupSalon,
                    ),
                    AutoRoute(
                      page: AppSettingsRoute.page,
                      path: DeepLinks.appSettings,
                    ),
                    AutoRoute(
                      page: SalonSettingsRoute.page,
                      path: DeepLinks.appSettings,
                    ),
                    AutoRoute(
                      page: SpecialistsManagementRoute.page,
                      path: DeepLinks.specialistsManagement,
                    ),
                    AutoRoute(
                      page: SpecialistEditingRoute.page,
                      path: DeepLinks.specialistEditing,
                      guards: <AutoRouteGuard>[SubscriptionGuard()],
                    ),
                    AutoRoute(
                      page: SpecialistDetailsRoute.page,
                      path: DeepLinks.specialistDetails,
                      guards: <AutoRouteGuard>[
                        CheckDataGuard(),
                      ],
                    ),
                    AutoRoute(
                      restorationId: (RouteMatch route) =>
                          '${route.name}-${route.pathParams.get('id')}',
                      page: FinancialHistoryRoute.page,
                      path: '${DeepLinks.financialHistory}/:id',
                    ),
                    AutoRoute(
                      page: NewContractRoute.page,
                      path: DeepLinks.newContract,
                      guards: <AutoRouteGuard>[SubscriptionGuard()],
                    ),
                    AutoRoute(
                      page: NewIncentiveRoute.page,
                      path: DeepLinks.newIncentive,
                      guards: <AutoRouteGuard>[SubscriptionGuard()],
                    ),
                    AutoRoute(
                      page: ServicesManagementRoute.page,
                      path: DeepLinks.servicesManagement,
                    ),
                    AutoRoute(
                      page: ServiceEditingRoute.page,
                      path: DeepLinks.serviceEditing,
                      guards: <AutoRouteGuard>[SubscriptionGuard()],
                    ),
                    AutoRoute(
                      page: ServicesPackageEditingRoute.page,
                      path: DeepLinks.servicesPackageEditing,
                      guards: <AutoRouteGuard>[SubscriptionGuard()],
                    ),
                    AutoRoute(
                      page: OpeningHoursRoute.page,
                      path: DeepLinks.openingHours,
                    ),
                    AutoRoute(
                      page: TermsAndConditionsRoute.page,
                      path: DeepLinks.termsAndConditions,
                    ),
                    AutoRoute(
                      page: SwitchAccountRoute.page,
                      path: DeepLinks.switchAccount,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ];
}
