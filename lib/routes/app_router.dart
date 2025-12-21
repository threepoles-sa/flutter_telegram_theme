import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:playx_version_update/playx_version_update.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:salon_template/modules/app/force_update_view.dart';
import 'package:salon_template/modules/app/intro_view.dart';
import 'package:salon_template/modules/authentication/login/login_view.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/modules/authentication/register/register_view.dart';
import 'package:salon_template/modules/authentication/update_phone_number/update_phone_number_view.dart';
import 'package:salon_template/modules/base_view/base_view.dart';
import 'package:salon_template/modules/create_post/create_post_view.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/feedback_view.dart';
import 'package:salon_template/modules/lists/help_center/help_center_view.dart';
import 'package:salon_template/modules/lists/lists_view.dart';
import 'package:salon_template/modules/lists/lists_view_base.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/account_information_view.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/app_settings_view.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/ui/views/invitation_view.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/opening_hours_view.dart';
import 'package:salon_template/modules/lists/sub_modules/pos_management/pos_management_view.dart';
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
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/views/subscriptions_view.dart';
import 'package:salon_template/modules/lists/sub_modules/switch_account/switch_account_view.dart';
import 'package:salon_template/modules/navigation_bar/navigation_bar_view.dart';
import 'package:salon_template/modules/new_reservation/new_reservation_view.dart';
import 'package:salon_template/modules/post_details/post_details_view.dart';
import 'package:salon_template/modules/reports/reports_view.dart';
import 'package:salon_template/modules/reservation_confirm/reservation_confirm_view.dart';
import 'package:salon_template/modules/reservation_details/reservation_details_view.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_base_view.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_view.dart';
import 'package:salon_template/modules/salon_paths/views/salon_path_view.dart';
import 'package:salon_template/modules/salon_settings/salon_settings_view.dart';
import 'package:salon_template/modules/setup_salon_complete/complete_account_view.dart';
import 'package:salon_template/modules/store/store_view.dart';
import 'package:salon_template/modules/suspended/suspended_view.dart';
import 'package:salon_template/modules/terms_conditions/terms_and_conditions_view.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/routes/guards/auth_route_guard.dart';
import 'package:salon_template/routes/guards/check_data_guard.dart';
import 'package:salon_template/routes/guards/complete_account_guard.dart';
import 'package:salon_template/routes/guards/new_reservation_guard.dart';
import 'package:salon_template/routes/guards/otp_guard.dart';
import 'package:salon_template/routes/guards/subscription_guard.dart';
import 'package:salon_template/routes/guards/switch_account_guard.dart';
import 'package:salon_template/widgets/place_picker_view.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends RootStackRouter {
  /// Centralized fallback routes for navigation after page refresh.
  /// When a user refreshes a page, browser history is lost.
  /// This map defines where each route should fallback to (its logical parent).
  ///
  /// Key: Route name (use the generated route class name without 'Route' suffix)
  /// Value: Builder function returning the fallback route (parent route)
  ///
  /// UPDATE THIS MAP WHEN ADDING NEW FULL-SCREEN ROUTES!
  static final Map<String, PageRouteInfo<dynamic> Function()>
  routeFallbacks = <String, PageRouteInfo<dynamic> Function()>{
    // === Lists Tab Direct Children ===
    'SalonSettings': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'SpecialistsManagement': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'ServicesManagement': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'Feedback': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'SetupSalon': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'AppSettings': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'SwitchAccount': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'Invitation': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'Subscriptions': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'PosManagement': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'AccountInformation': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),
    'HelpCenter': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
      ],
    ),

    // === Purchases Management Children ===
    'NewPurchase': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        const PurchasesManagementBaseRoute(
          children: <PageRouteInfo<Object?>>[PurchasesManagementRoute()],
        ),
      ],
    ),
    'PurchaseDetails': () => NavigationBarRoute(
      children: <PageRouteInfo<Object?>>[
        const PurchasesManagementBaseRoute(
          children: <PageRouteInfo<Object?>>[PurchasesManagementRoute()],
        ),
      ],
    ),

    // === Specialists Management Children ===
    'SpecialistEditing': () => SpecialistsManagementRoute(),
    'SpecialistDetails': () => SpecialistsManagementRoute(),
    'FinancialHistory': () => SpecialistsManagementRoute(),
    'NewContract': () => SpecialistsManagementRoute(),
    'NewIncentive': () => SpecialistsManagementRoute(),

    // === Services Management Children ===
    'ServicesPackageEditing': () => ServicesManagementRoute(),
    'ServiceEditing': () => ServicesManagementRoute(),

    // === Salon Settings Children ===
    'OpeningHours': () => const SalonSettingsRoute(),
    'SalonPath': () => const SalonSettingsRoute(),

    // === Feedback Children ===
    'CreatePost': () => const FeedbackRoute(),
    'PostDetails': () => const FeedbackRoute(),

    // === Special Cases (auth-based fallback) ===
    'TermsAndConditions': () {
      // Fallback based on auth state: authenticated -> Lists, unauthenticated -> Register
      if (GetIt.I.isRegistered<AppServices>() &&
          GetIt.I.get<AppServices>().user != null) {
        return NavigationBarRoute(
          children: <PageRouteInfo<Object?>>[
            ListsViewBaseRoute(
              children: <PageRouteInfo<Object?>>[ListsRoute()],
            ),
          ],
        );
      }
      return RegisterRoute();
    },
  };

  @override
  List<AutoRoute> get routes => <AutoRoute>[
    AutoRoute(page: ForceUpdateRoute.page, path: DeepLinks.forceUpdateScreen),
    AutoRoute(
      page: IntroRoute.page,
      path: DeepLinks.introScreen,
      initial: true,
    ),
    AutoRoute(page: SuspendedRoute.page, path: DeepLinks.suspendedScreen),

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
    AutoRoute(page: CompleteAccountRoute.page, path: DeepLinks.completeAccount),
    AutoRoute(page: UpdatePhoneNumberRoute.page),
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
    ), // New Reservation
    // **************************
    // * App Routes             *
    // **************************
    AutoRoute(
      page: BaseRoute.page,
      path: '/',
      guards: <AutoRouteGuard>[
        CheckDataGuard(),
        AuthRouteGuard(),
        CompleteAccountGuard(),
      ],
      children: <AutoRoute>[
        AutoRoute(
          page: NewReservationRoute.page,
          path: DeepLinks.newReservation,
          restorationId: (RouteMatch route) => route.name,
          guards: <AutoRouteGuard>[NewReservationGuard(), SubscriptionGuard()],
        ),
        AutoRoute(
          page: NavigationBarRoute.page,
          path: DeepLinks.navigationBar,
          initial: true,
          guards: <AutoRouteGuard>[CheckDataGuard(), AuthRouteGuard()],
          children: <AutoRoute>[
            // Reservation Management
            AutoRoute(
              page: ReservationManagementBaseRoute.page,
              path: DeepLinks.reservationManagement,
              children: <AutoRoute>[
                // Main Reservation Management View
                AutoRoute(page: ReservationManagementRoute.page, initial: true),

                // Confirm Reservation
                AutoRoute(
                  page: ReservationConfirmRoute.page,
                  path: DeepLinks.reservationConfirm,
                  guards: <AutoRouteGuard>[SubscriptionGuard()],
                ),

                // Reservation Details
                AutoRoute(
                  restorationId: (RouteMatch route) =>
                      '${route.name}-${route.params.get('id')}',
                  page: ReservationDetailsRoute.page,
                  path: '${DeepLinks.reservationDetails}/:id',
                ),

                // Calendar Day Detail
                // AutoRoute(
                //   page: CalendarDayDetailRoute.page,
                //   path: 'calendar-day',
                // ),
              ],
            ),

            // Main Purchases Management View
            AutoRoute(
              page: PurchasesManagementBaseRoute.page,
              path: DeepLinks.purchasesManagement,
              children: <AutoRoute>[
                AutoRoute(page: PurchasesManagementRoute.page, initial: true),
              ],
            ),

            // Reports
            AutoRoute(page: ReportsRoute.page, path: DeepLinks.reports),

            // Lists
            AutoRoute(
              page: ListsViewBaseRoute.page,
              path: DeepLinks.listsBase,
              children: <AutoRoute>[
                // Main Lists View
                AutoRoute(page: ListsRoute.page, initial: true),
              ],
            ),
          ],
        ),

        // Account Information
        AutoRoute(
          page: AccountInformationRoute.page,
          path: DeepLinks.accountInformation,
          guards: <AutoRouteGuard>[CheckDataGuard(), AuthRouteGuard()],
        ),

        AutoRoute(
          page: NewPurchaseRoute.page,
          path: DeepLinks.newPurchase,
          restorationId: (RouteMatch route) => route.name,
          guards: <AutoRouteGuard>[SubscriptionGuard()],
        ),

        AutoRoute(
          restorationId: (RouteMatch route) =>
              '${route.name}-${route.params.get('id')}',
          page: PurchaseDetailsRoute.page,
          path: '${DeepLinks.purchaseDetails}/:id',
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),

        AutoRoute(page: SetupSalonRoute.page, path: DeepLinks.setupSalon),
        AutoRoute(page: AppSettingsRoute.page, path: DeepLinks.appSettings),
        AutoRoute(page: SalonSettingsRoute.page, path: DeepLinks.salonSettings),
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
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),
        AutoRoute(
          restorationId: (RouteMatch route) =>
              '${route.name}-${route.params.get('id')}',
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
        AutoRoute(page: OpeningHoursRoute.page, path: DeepLinks.openingHours),
        AutoRoute(page: SubscriptionsRoute.page, path: DeepLinks.subscriptions),
        AutoRoute(
          page: TermsAndConditionsRoute.page,
          path: DeepLinks.termsAndConditions,
        ),
        AutoRoute(page: InvitationRoute.page, path: DeepLinks.invitation),
        AutoRoute(page: HelpCenterRoute.page, path: DeepLinks.helpCenter),
        AutoRoute(page: SwitchAccountRoute.page, path: DeepLinks.switchAccount),
        AutoRoute(page: PosManagementRoute.page, path: DeepLinks.posManagement),
        AutoRoute(page: FeedbackRoute.page, path: DeepLinks.feedback),
        AutoRoute(page: CreatePostRoute.page, path: DeepLinks.newFeedback),
        AutoRoute(page: PostDetailsRoute.page),
        AutoRoute(page: SalonPathRoute.page, path: DeepLinks.salonPath),
      ],
    ),
  ];
}
