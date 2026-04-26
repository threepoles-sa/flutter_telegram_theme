import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:playx_version_update/playx_version_update.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/repositories/feedback_repository.dart';
import 'package:salon_template/modules/app/force_update_view.dart';
import 'package:salon_template/modules/app/intro_view.dart';
import 'package:salon_template/modules/appearance/appearance_view.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/modules/authentication/update_phone_number/update_phone_number_view.dart';
import 'package:salon_template/modules/base_view/base_view.dart';
import 'package:salon_template/modules/branches/branches_base_view.dart';
import 'package:salon_template/modules/branches/branches_view.dart';
import 'package:salon_template/modules/campaign/campaign_view.dart';
import 'package:salon_template/modules/client_management/client_details_view.dart';
import 'package:salon_template/modules/create_post/create_post_view.dart';
import 'package:salon_template/modules/env_management/env_management_view.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/feedback_view.dart';
import 'package:salon_template/modules/home/home_view.dart';
import 'package:salon_template/modules/join_salon/join_salon_view.dart';
import 'package:salon_template/modules/lists/help_center/help_center_view.dart';
import 'package:salon_template/modules/lists/lists_view.dart';
import 'package:salon_template/modules/lists/lists_view_base.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/account_information_view.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/app_settings_view.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/ui/views/invitation_view.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/opening_hours_view.dart';
import 'package:salon_template/modules/lists/sub_modules/organizations_to_user_join_requests/views/organizations_to_user_join_requests_view.dart';
import 'package:salon_template/modules/lists/sub_modules/pos_management/pos_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_management_base_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/new_purchase_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/purchase_details/purchase_details_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/services_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/service_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_bulk_editing/services_bulk_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_package_editing/services_package_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/setup_salon_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/specialists_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/new_contract/new_contract_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/new_incentive/new_incentive_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/role_editing/role_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_details/specialist_details_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/specialist_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/team_contracts/financial_history_view.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/views/payment_result_view.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/views/subscription_checkout_view.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/views/subscriptions_view.dart';
import 'package:salon_template/modules/lists/sub_modules/switch_account/switch_account_view.dart';
import 'package:salon_template/modules/lists/sub_modules/users_to_organization_join_requests/users_to_organization_join_requests_view.dart';
import 'package:salon_template/modules/navigation_bar/navigation_bar_view.dart';
import 'package:salon_template/modules/new_reservation/new_reservation_view.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/onboarding_view.dart';
import 'package:salon_template/modules/post_details/post_details_view.dart';
import 'package:salon_template/modules/public_registration/public_registration_view.dart';
import 'package:salon_template/modules/reports/reports_view.dart';
import 'package:salon_template/modules/reservation_confirm/reservation_confirm_view.dart';
import 'package:salon_template/modules/reservation_details/reservation_details_view.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_base_view.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_view.dart';
import 'package:salon_template/modules/reservation_website_management/reservation_website_management_view.dart';
import 'package:salon_template/modules/reservation_website_management/views/salon_path_view.dart';
import 'package:salon_template/modules/salon_settings/salon_settings_view.dart';
import 'package:salon_template/modules/shareek_whats/shareek_whats_chat_view.dart';
import 'package:salon_template/modules/shareek_whats/shareek_whats_config/shareek_whats_config_view.dart';
import 'package:salon_template/modules/shareek_whats/shareek_whats_view.dart';
import 'package:salon_template/modules/store/store_view.dart';
import 'package:salon_template/modules/custom_templates/custom_templates_view.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/presentation/ui/views/ratings_view.dart';
import 'package:salon_template/modules/invoice_templates/invoice_templates_view.dart';
import 'package:salon_template/modules/suspended/suspended_view.dart';
import 'package:salon_template/modules/terms_conditions/terms_and_conditions_view.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/routes/guards/auth_route_guard.dart';
import 'package:salon_template/routes/guards/check_data_guard.dart';
import 'package:salon_template/routes/guards/complete_account_guard.dart';
import 'package:salon_template/routes/guards/new_reservation_guard.dart';
import 'package:salon_template/routes/guards/otp_guard.dart';
import 'package:salon_template/routes/guards/salon_code_join_guard.dart';
import 'package:salon_template/routes/guards/salon_code_registration_guard.dart';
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
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends RootStackRouter {
  // Note: Route fallbacks are now centralized in NavigationFallbackHelper.
  // See lib/helper/navigation_fallback_helper.dart for fallback definitions.

  // Shared paths used multiple times in this router.
  // Using variables reduces duplicated literals and keeps paths consistent.
  static final String _termsPathRoot = '/${DeepLinks.termsAndConditions}';
  static final String _termsPath = DeepLinks.termsAndConditions;
  static final String _switchAccountPathRoot = '/${DeepLinks.switchAccount}';
  static final String _switchAccountPath = DeepLinks.switchAccount;

  @override
  List<AutoRoute> get routes => <AutoRoute>[
    AutoRoute(page: EnvManagementRoute.page, path: DeepLinks.envManagement),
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
      page: OnboardingRoute.page,
      path: DeepLinks.onboarding,
      guards: <AutoRouteGuard>[CheckDataGuard()],
    ),
    CustomRoute(
      page: OtpRoute.page,
      path: DeepLinks.otp,
      keepHistory: false,
      guards: <AutoRouteGuard>[CheckDataGuard(), OtpGuard()],
      transitionsBuilder: TransitionsBuilders.fadeIn,
    ),
    AutoRoute(page: UpdatePhoneNumberRoute.page),
    AutoRoute(
      page: PlacePickerRoute.page,
      path: DeepLinks.placePicker,
      guards: <AutoRouteGuard>[CheckDataGuard()],
    ),

    AutoRoute(page: TermsAndConditionsRoute.page, path: _termsPathRoot),

    AutoRoute(
      page: SwitchAccountRoute.page,
      path: _switchAccountPathRoot,
      guards: <AutoRouteGuard>[CheckDataGuard(), SwitchAccountGuard()],
    ),

    AutoRoute(
      page: PublicRegistrationRoute.page,
      path: DeepLinks.publicRegistration,
      guards: <AutoRouteGuard>[CheckDataGuard()],
    ),

    AutoRoute(
      page: JoinSalonRoute.page,
      path: '/${DeepLinks.joinSalon}',
      guards: <AutoRouteGuard>[CheckDataGuard(), AuthRouteGuard()],
    ),

    // Ensure deep-links to /branches with salon_code are intercepted for
    // authenticated and unauthenticated users by matching the path at the
    // top level first.
    AutoRoute(
      page: BranchesBaseRoute.page,
      path: '/${DeepLinks.branches}',
      guards: <AutoRouteGuard>[
        CheckDataGuard(),
        SalonCodeJoinGuard(),
        SalonCodeRegistrationGuard(),
      ],
      children: <AutoRoute>[
        AutoRoute(
          page: BranchesRoute.page,
          initial: true,
          guards: <AutoRouteGuard>[SalonCodeJoinGuard()],
        ),
        AutoRoute(
          page: OrganizationsToUserJoinRequestsRoute.page,
          path: DeepLinks.organizationsToUserJoinRequests,
        ),
        AutoRoute(
          page: UsersToOrganizationJoinRequestsRoute.page,
          path: DeepLinks.usersToOrganizationJoinRequests,
        ),
      ],
    ),

    // New Reservation
    // **************************
    // * App Routes             *
    // **************************
    AutoRoute(
      page: BaseRoute.page,
      path: '/',
      guards: <AutoRouteGuard>[
        SalonCodeJoinGuard(),
        SalonCodeRegistrationGuard(),
        CheckDataGuard(),
        AuthRouteGuard(),
        CompleteAccountGuard(),
      ],
      children: <AutoRoute>[
        AutoRoute(page: HomeRoute.page),
        AutoRoute(page: JoinSalonRoute.page, path: DeepLinks.joinSalon),
        AutoRoute(
          page: UsersToOrganizationJoinRequestsRoute.page,
          path: DeepLinks.usersToOrganizationJoinRequests,
        ),
        AutoRoute(
          page: BranchesBaseRoute.page,
          path: DeepLinks.branches,
          guards: <AutoRouteGuard>[CheckDataGuard(), SalonCodeJoinGuard()],
          children: <AutoRoute>[
            AutoRoute(
              page: BranchesRoute.page,
              initial: true,
              guards: <AutoRouteGuard>[SalonCodeJoinGuard()],
            ),
            AutoRoute(
              page: OrganizationsToUserJoinRequestsRoute.page,
              path: DeepLinks.organizationsToUserJoinRequests,
            ),
            AutoRoute(
              page: UsersToOrganizationJoinRequestsRoute.page,
              path: DeepLinks.usersToOrganizationJoinRequests,
            ),
          ],
        ),

        AutoRoute(
          page: NewReservationRoute.page,
          path: DeepLinks.newReservation,
          restorationId: (RouteMatch route) => route.name,
          guards: <AutoRouteGuard>[NewReservationGuard(), SubscriptionGuard()],
        ),

        // Reservation Details
        AutoRoute(
          restorationId: (RouteMatch route) =>
              '${route.name}-${route.params.get('id')}',
          page: ReservationDetailsRoute.page,
          path: '${DeepLinks.reservationDetails}/:id',
        ),

        AutoRoute(
          restorationId: (RouteMatch route) =>
              '${route.name}-${route.params.get('id')}',
          page: PurchaseDetailsRoute.page,
          path: '${DeepLinks.purchaseDetails}/:id',
          guards: <AutoRouteGuard>[CheckDataGuard()],
        ),

        AutoRoute(
          page: NavigationBarRoute.page,
          path: DeepLinks.navigationBar,
          initial: true,
          guards: <AutoRouteGuard>[CheckDataGuard(), AuthRouteGuard()],
          children: <AutoRoute>[
            // Home tab
            AutoRoute(page: HomeRoute.page, path: 'home', initial: true),
            AutoRoute(page: JoinSalonRoute.page, path: DeepLinks.joinSalon),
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

                // Client Details (for master-detail support)
                AutoRoute(
                  restorationId: (RouteMatch route) =>
                      '${route.name}-${route.params.get('id')}',
                  page: ClientDetailsRoute.page,
                  path: 'client/:id',
                ),
              ],
            ),

            // Main Purchases Management View
            AutoRoute(
              page: PurchasesManagementBaseRoute.page,
              path: DeepLinks.purchasesManagement,
              children: <AutoRoute>[
                AutoRoute(page: PurchasesManagementRoute.page, initial: true),
                AutoRoute(
                  restorationId: (RouteMatch route) =>
                      '${route.name}-${route.params.get('id')}',
                  page: PurchaseDetailsRoute.page,
                  path: '${DeepLinks.purchaseDetails}/:id',
                  guards: <AutoRouteGuard>[CheckDataGuard()],
                ),
              ],
            ),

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

        // Reports
        AutoRoute(page: ReportsRoute.page, path: DeepLinks.reports),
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
          page: RoleEditingRoute.page,
          path: DeepLinks.roleEditing,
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
          path: '${DeepLinks.teamContracts}/:id',
        ),
        AutoRoute(page: FinancialHistoryContractsStandaloneRoute.page),
        AutoRoute(page: FinancialHistoryIncentivesStandaloneRoute.page),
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
          page: ServicesBulkEditingRoute.page,
          guards: <AutoRouteGuard>[SubscriptionGuard()],
        ),
        AutoRoute(page: OpeningHoursRoute.page, path: DeepLinks.openingHours),
        AutoRoute(page: SubscriptionsRoute.page, path: DeepLinks.subscriptions),
        AutoRoute(page: TermsAndConditionsRoute.page, path: _termsPath),
        AutoRoute(
          page: SubscriptionCheckoutRoute.page,
          path: '${DeepLinks.checkout}/:planId',
        ),
        AutoRoute(page: PaymentResultRoute.page, path: DeepLinks.paymentResult),
        AutoRoute(page: InvitationRoute.page, path: DeepLinks.invitation),
        AutoRoute(page: HelpCenterRoute.page, path: DeepLinks.helpCenter),
        AutoRoute(page: SwitchAccountRoute.page, path: _switchAccountPath),
        AutoRoute(page: PosManagementRoute.page, path: DeepLinks.posManagement),
        AutoRoute(page: FeedbackRoute.page, path: DeepLinks.feedback),
        AutoRoute(page: CreatePostRoute.page, path: DeepLinks.newFeedback),
        AutoRoute(
          restorationId: (RouteMatch route) =>
              '${route.name}-${route.params.get('chatId')}',
          page: ShareekWhatsChatRoute.page,
          path: '${DeepLinks.shareekWhatsChat}/:chatId',
        ),
        AutoRoute(
          page: ShareekWhatsConfigRoute.page,
          path: DeepLinks.shareekWhatsConfig,
        ),
        AutoRoute(page: PostDetailsRoute.page),
        AutoRoute(
          page: ReservationWebsiteManagementRoute.page,
          path: DeepLinks.reservationWebsiteManagement,
        ),
        AutoRoute(page: ShareekWhatsRoute.page, path: DeepLinks.shareekWhats),
        AutoRoute(page: CampaignRoute.page, path: DeepLinks.campaign),
        AutoRoute(page: RatingsRoute.page, path: DeepLinks.ratings),
        AutoRoute(page: AppearanceRoute.page, path: DeepLinks.appearance),
        AutoRoute(
          page: InvoiceTemplatesRoute.page,
          path: DeepLinks.invoiceTemplates,
        ),
        AutoRoute(
          page: CustomTemplatesRoute.page,
          path: DeepLinks.customTemplates,
        ),
      ],
    ),
  ];
}
