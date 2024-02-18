import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/modules/app/intro_view.dart';
import 'package:salon_template/modules/authentication/login/login_view.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/modules/authentication/register/register_view.dart';
import 'package:salon_template/modules/lists/lists_view.dart';
import 'package:salon_template/modules/lists/lists_view_base.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/account_information_view.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/app_settings_view.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/opening_hours_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_base_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/new_purchase_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/purchase_details/purchase_details_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/services_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/service_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_package_editing/services_package_editing_view.dart';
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
import 'package:salon_template/modules/store/store_view.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/routes/guards/auth_route_guard.dart';
import 'package:salon_template/routes/guards/check_data_guard.dart';
import 'package:salon_template/routes/guards/new_reservation_guard.dart';
import 'package:salon_template/routes/guards/otp_guard.dart';
import 'package:salon_template/widgets/place_picker_view.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => <AutoRoute>[
        AutoRoute(
          page: IntroRoute.page,
          path: DeepLinks.introScreen,
          initial: true,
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
          page: RegisterRoute.page,
          path: DeepLinks.register,
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),
        AutoRoute(
          page: PlacePickerRoute.page,
          path: DeepLinks.placePicker,
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),

        // **************************
        // * App Routes             *
        // **************************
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
              guards: <AutoRouteGuard>[
                CheckDataGuard(),
              ],
              children: <AutoRoute>[
                // Main Reservation Management View
                AutoRoute(
                  page: ReservationManagementRoute.page,
                  initial: true,
                  guards: <AutoRouteGuard>[
                    CheckDataGuard(),
                  ],
                ),
                // New Reservation
                AutoRoute(
                  restorationId: (RouteMatch route) =>
                      '${route.name}-${route.pathParams.get('id')}',
                  page: NewReservationRoute.page,
                  path: DeepLinks.newReservation,
                  guards: <AutoRouteGuard>[
                    NewReservationGuard(),
                    CheckDataGuard(),
                  ],
                ),
                // Confirm Reservation
                AutoRoute(
                  page: ReservationConfirmRoute.page,
                  path: DeepLinks.reservationConfirm,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                // Confirm Reservation
                AutoRoute(
                  page: ReservationDetailsRoute.page,
                  path: DeepLinks.reservationDetails,
                  guards: <AutoRouteGuard>[
                    CheckDataGuard(),
                  ],
                ),
              ],
            ),

            // Store
            AutoRoute(
              page: StoreRoute.page,
              path: DeepLinks.store,
              guards: <AutoRouteGuard>[CheckDataGuard()],
            ),

            // Reports
            AutoRoute(
              page: ReportsRoute.page,
              path: DeepLinks.reports,
              guards: <AutoRouteGuard>[CheckDataGuard()],
            ),

            // Lists
            AutoRoute(
              page: ListsViewBaseRoute.page,
              path: DeepLinks.listsBase,
              guards: <AutoRouteGuard>[CheckDataGuard()],
              children: <AutoRoute>[
                AutoRoute(
                  page: ListsRoute.page,
                  path: DeepLinks.lists,
                  initial: true,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: AccountInformationRoute.page,
                  path: DeepLinks.accountInformation,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: PurchasesBaseRoute.page,
                  path: DeepLinks.purchasesManagement,
                  guards: <AutoRouteGuard>[
                    CheckDataGuard(),
                  ],
                  children: <AutoRoute>[
                    AutoRoute(
                      page: PurchasesManagementRoute.page,
                      initial: true,
                      guards: <AutoRouteGuard>[CheckDataGuard()],
                    ),
                    AutoRoute(
                      page: NewPurchaseRoute.page,
                      path: DeepLinks.newPurchase,
                      guards: <AutoRouteGuard>[CheckDataGuard()],
                    ),
                    AutoRoute(
                      page: PurchaseDetailsRoute.page,
                      path: DeepLinks.purchaseDetails,
                      guards: <AutoRouteGuard>[
                        CheckDataGuard(),
                      ],
                    ),
                  ],
                ),
                AutoRoute(
                  page: AppSettingsRoute.page,
                  path: DeepLinks.appSettings,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: SpecialistsManagementRoute.page,
                  path: DeepLinks.specialistsManagement,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: SpecialistEditingRoute.page,
                  path: DeepLinks.specialistEditing,
                ),
                AutoRoute(
                  page: SpecialistDetailsRoute.page,
                  path: DeepLinks.specialistDetails,
                  guards: <AutoRouteGuard>[
                    CheckDataGuard(),
                  ],
                ),
                AutoRoute(
                  page: FinancialHistoryRoute.page,
                  path: DeepLinks.financialHistory,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: NewContractRoute.page,
                  path: DeepLinks.newContract,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: NewIncentiveRoute.page,
                  path: DeepLinks.newIncentive,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: ServicesManagementRoute.page,
                  path: DeepLinks.servicesManagement,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: ServiceEditingRoute.page,
                  path: DeepLinks.serviceEditing,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: ServicesPackageEditingRoute.page,
                  path: DeepLinks.servicesPackageEditing,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: OpeningHoursRoute.page,
                  path: DeepLinks.openingHours,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
                AutoRoute(
                  page: SwitchAccountRoute.page,
                  path: DeepLinks.switchAccount,
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
              ],
            ),
          ],
        ),
      ];
}
