import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/quick_access_helper.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/modules/home/widgets/quick_action.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/feature_control.dart';

// ---------------------------------------------------------------------------
// Static route definition – compile-time metadata for one trackable route.
// ---------------------------------------------------------------------------

/// Describes how a single route should appear and behave in Quick Access.
///
/// All fields are static – they never change at runtime.
/// Use [QuickAccessItem.resolveAll] to turn definitions into displayable items.
class _RouteDefinition {
  const _RouteDefinition({
    required this.icon,
    required this.titleBuilder,
    required this.navigate,
    this.permissionCheck,
  });

  /// Icon shown on the button.
  final IconData icon;

  /// Builds the localized display name (called lazily so locale is ready).
  final String Function() titleBuilder;

  /// Optional gate; when it returns `false` the entry is hidden entirely.
  final bool Function()? permissionCheck;

  /// Performs the navigation when the button is tapped.
  final void Function(BuildContext context) navigate;
}

// ---------------------------------------------------------------------------
// Resolved runtime item – combines static metadata with the computed score.
// ---------------------------------------------------------------------------

/// A fully-resolved Quick Access entry ready for display and sorting.
///
/// Created via [resolveAll]; carries the computed relevance [score] so
/// consumers can inspect, debug, or re-sort items without touching the helper.
class QuickAccessItem {
  const QuickAccessItem({
    required this.routeName,
    required this.icon,
    required this.title,
    required this.score,
    required this.onTap,
  });

  /// The route identifier (matches the value in [QuickAccessHelper]).
  final String routeName;

  /// Icon displayed on the button.
  final IconData icon;

  /// Localized display name.
  final String title;

  /// Relevance score used for ranking (higher = shown first).
  /// Combine of visit frequency and recency boost — see [QuickAccessHelper].
  final double score;

  /// Callback executed when the button is tapped.
  final VoidCallback onTap;

  // -------------------------------------------------------------------------
  // Factory
  // -------------------------------------------------------------------------

  /// Resolves the full Quick Access list, ready for display.
  ///
  /// Resolution order:
  ///   1. **Pinned routes** (`preferences.quickAccessPinnedRoutes`) — always
  ///      shown first, in pin order, with `score: double.infinity`.
  ///   2. **Ranked routes** — scored by visit frequency + recency, filling the
  ///      remaining slots up to `preferences.quickAccessLimit`.
  ///
  /// Routes absent from [registry], blocked by `permissionCheck`, or present
  /// in `preferences.quickAccessHiddenRoutes` are silently skipped.
  static List<QuickAccessItem> resolveAll({
    required Map<String, _RouteDefinition> registry,
    required UserPreferences preferences,
    required BuildContext context,
  }) {
    final Set<String> hidden = preferences.quickAccessHiddenRoutes.toSet();

    // -- 1. Pinned routes (always first, in user-defined order) ---------------
    final List<QuickAccessItem> pinnedItems = preferences
        .quickAccessPinnedRoutes
        .where((String r) => !hidden.contains(r))
        .map((String routeName) {
          final _RouteDefinition? def = registry[routeName];
          if (def == null) {
            return null;
          }
          if (def.permissionCheck?.call() == false) {
            return null;
          }
          return QuickAccessItem(
            routeName: routeName,
            icon: def.icon,
            title: def.titleBuilder(),
            score: double.infinity,
            onTap: () => def.navigate(context),
          );
        })
        .whereType<QuickAccessItem>()
        .toList();

    // -- 2. Ranked routes fill remaining slots --------------------------------
    final List<({String routeName, double score})> ranked =
        QuickAccessHelper.rankedRoutes(preferences: preferences);

    final List<QuickAccessItem> rankedItems = <QuickAccessItem>[];
    for (final (:String routeName, :double score) in ranked) {
      final _RouteDefinition? def = registry[routeName];
      if (def == null) {
        continue;
      }
      if (def.permissionCheck?.call() == false) {
        continue;
      }

      rankedItems.add(
        QuickAccessItem(
          routeName: routeName,
          icon: def.icon,
          title: def.titleBuilder(),
          score: score,
          onTap: () => def.navigate(context),
        ),
      );
    }

    // -- 3. Fallback routes fill remaining slots when history is sparse --------
    final Set<String> existing = <String>{
      ...pinnedItems.map((QuickAccessItem i) => i.routeName),
      ...rankedItems.map((QuickAccessItem i) => i.routeName),
    };
    for (final String routeName in _kFallbackRoutes) {
      if (pinnedItems.length + rankedItems.length >=
          preferences.quickAccessLimit) {
        break;
      }
      if (existing.contains(routeName)) {
        continue;
      }
      if (hidden.contains(routeName)) {
        continue;
      }
      final _RouteDefinition? def = registry[routeName];
      if (def == null) {
        continue;
      }
      if (def.permissionCheck?.call() == false) {
        continue;
      }
      existing.add(routeName);
      rankedItems.add(
        QuickAccessItem(
          routeName: routeName,
          icon: def.icon,
          title: def.titleBuilder(),
          score: 0,
          onTap: () => def.navigate(context),
        ),
      );
    }

    return <QuickAccessItem>[
      ...pinnedItems,
      ...rankedItems,
    ].take(preferences.quickAccessLimit).toList();
  }
}

// ---------------------------------------------------------------------------
// Fallback routes – shown when history has fewer than [quickAccessLimit] items.
// Ordered by importance; permission-gated entries are skipped automatically.
// ---------------------------------------------------------------------------
const List<String> _kFallbackRoutes = <String>[
  NewReservationRoute.name,
  NewPurchaseRoute.name,
  ServicesManagementRoute.name,
  SpecialistsManagementRoute.name,
];

// ---------------------------------------------------------------------------
// Registry – maps every known route name to its static definition.
// To add a new route: insert one entry here and nowhere else.
// ---------------------------------------------------------------------------
final Map<String, _RouteDefinition> _kRouteRegistry =
    <String, _RouteDefinition>{
      AppSettingsRoute.name: _RouteDefinition(
        icon: Icons.tune_outlined,
        titleBuilder: () => LocaleKeys.app_settings.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const AppSettingsRoute()),
      ),
      AppearanceRoute.name: _RouteDefinition(
        icon: Icons.palette_outlined,
        titleBuilder: () => LocaleKeys.appearance.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const AppearanceRoute()),
      ),
      JoinSalonRoute.name: _RouteDefinition(
        icon: Icons.group_add_outlined,
        titleBuilder: () => LocaleKeys.join_salon.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(JoinSalonRoute()),
      ),
      // BranchesBaseRoute.name: _RouteDefinition(
      //   icon: Icons.storefront_outlined,
      //   titleBuilder: () => LocaleKeys.salon_branches.tr(),
      //   navigate: (BuildContext ctx) =>
      //       ctx.appRouter.navigate(const BranchesBaseRoute()),
      // ),
      BranchesRoute.name: _RouteDefinition(
        icon: Icons.storefront_outlined,
        titleBuilder: () => LocaleKeys.salon_branches.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const BranchesBaseRoute()),
      ),
      ReportsRoute.name: _RouteDefinition(
        icon: Icons.bar_chart_outlined,
        titleBuilder: () => LocaleKeys.financial_reports.tr(),
        permissionCheck: () =>
            PermissionHelper.hasAnyPermission(<PermissionKey>[
              PermissionKey.viewGeneralReports,
              PermissionKey.viewFinancialReports,
              PermissionKey.viewPurchaseReports,
              PermissionKey.viewTeamReports,
            ]),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const ReportsRoute()),
      ),
      OpeningHoursRoute.name: _RouteDefinition(
        icon: Icons.schedule_outlined,
        titleBuilder: () => LocaleKeys.working_hours.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewWorkingHours),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(OpeningHoursRoute()),
      ),
      SubscriptionsRoute.name: _RouteDefinition(
        icon: Icons.workspace_premium_outlined,
        titleBuilder: () => LocaleKeys.subscriptions_record.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.manageSubscription),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const SubscriptionsRoute()),
      ),
      FeedbackRoute.name: _RouteDefinition(
        icon: Icons.feedback_outlined,
        titleBuilder: () => LocaleKeys.suggestions_and_complaints.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const FeedbackRoute()),
      ),
      HelpCenterRoute.name: _RouteDefinition(
        icon: Icons.help_outline,
        titleBuilder: () => LocaleKeys.help_center.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(HelpCenterRoute()),
      ),
      InvitationRoute.name: _RouteDefinition(
        icon: Icons.mail_outline,
        titleBuilder: () => LocaleKeys.share_app.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const InvitationRoute()),
      ),
      PosManagementRoute.name: _RouteDefinition(
        icon: Icons.point_of_sale_outlined,
        titleBuilder: () => LocaleKeys.pos_management.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewPosDevices),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(PosManagementRoute()),
      ),
      SalonSettingsRoute.name: _RouteDefinition(
        icon: Icons.store_mall_directory_outlined,
        titleBuilder: () => LocaleKeys.salon_settings.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(SalonSettingsRoute()),
      ),
      InvoiceTemplatesRoute.name: _RouteDefinition(
        icon: Icons.description_outlined,
        titleBuilder: () => LocaleKeys.invoice_templates_title.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const InvoiceTemplatesRoute()),
      ),
      CustomTemplatesRoute.name: _RouteDefinition(
        icon: FontAwesomeIcons.filePen,
        titleBuilder: () => LocaleKeys.custom_templates_title.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const CustomTemplatesRoute()),
      ),
      ServicesManagementRoute.name: _RouteDefinition(
        icon: Icons.spa_outlined,
        titleBuilder: () => LocaleKeys.services_and_packages.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewServices),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(ServicesManagementRoute()),
      ),
      SpecialistsManagementRoute.name: _RouteDefinition(
        icon: Icons.groups_outlined,
        titleBuilder: () => LocaleKeys.team.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewTeam),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(SpecialistsManagementRoute()),
      ),
      ReservationWebsiteManagementRoute.name: _RouteDefinition(
        icon: Icons.public_outlined,
        titleBuilder: () =>
            LocaleKeys.reservation_website_management_title.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.viewSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const ReservationWebsiteManagementRoute()),
      ),
      ShareekWhatsRoute.name: _RouteDefinition(
        icon: Icons.chat_bubble_outline,
        titleBuilder: () => LocaleKeys.shareek_whats.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.editSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const ShareekWhatsRoute()),
      ),
      ShareekWhatsConfigRoute.name: _RouteDefinition(
        icon: Icons.settings_suggest_outlined,
        titleBuilder: () => LocaleKeys.shareek_whats.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.editSalonSettings),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const ShareekWhatsConfigRoute()),
      ),
      SwitchAccountRoute.name: _RouteDefinition(
        icon: Icons.switch_account_outlined,
        titleBuilder: () => LocaleKeys.switch_account.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const SwitchAccountRoute()),
      ),
      TermsAndConditionsRoute.name: _RouteDefinition(
        icon: Icons.gavel_outlined,
        titleBuilder: () => LocaleKeys.terms_and_conditions.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const TermsAndConditionsRoute()),
      ),
      UsersToOrganizationJoinRequestsRoute.name: _RouteDefinition(
        icon: Icons.how_to_reg_outlined,
        titleBuilder: () => LocaleKeys.join_requests_received.tr(),
        navigate: (BuildContext ctx) => ctx.appRouter.navigate(
          const UsersToOrganizationJoinRequestsRoute(),
        ),
      ),
      StoreRoute.name: _RouteDefinition(
        icon: Icons.store_outlined,
        titleBuilder: () => LocaleKeys.the_store.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const StoreRoute()),
      ),
      CampaignRoute.name: _RouteDefinition(
        icon: Icons.campaign_outlined,
        titleBuilder: () => LocaleKeys.campaign_eid_title.tr(),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(const CampaignRoute()),
        permissionCheck: () =>
            FeatureControl.instance.isCampaignEnabled &&
            PermissionHelper.hasPermission(PermissionKey.manageCampaigns),
      ),
      NewReservationRoute.name: _RouteDefinition(
        icon: Icons.add_circle_outline,
        titleBuilder: () => LocaleKeys.add_reservation.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.createAppointment),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(NewReservationRoute()),
      ),
      NewPurchaseRoute.name: _RouteDefinition(
        icon: Icons.shopping_cart_outlined,
        titleBuilder: () => LocaleKeys.add_purchase.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.createPurchase),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(NewPurchaseRoute()),
      ),
      ServiceEditingRoute.name: _RouteDefinition(
        icon: Icons.spa_outlined,
        titleBuilder: () => LocaleKeys.adding_new_service.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.createService),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(ServiceEditingRoute()),
      ),
      SpecialistEditingRoute.name: _RouteDefinition(
        icon: Icons.person_add_outlined,
        titleBuilder: () => LocaleKeys.adding_new_team_member.tr(),
        permissionCheck: () =>
            PermissionHelper.hasPermission(PermissionKey.addTeamMember),
        navigate: (BuildContext ctx) =>
            ctx.appRouter.navigate(SpecialistEditingRoute()),
      ),
    };

class HomeQuickAccessSection extends StatelessWidget {
  const HomeQuickAccessSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<UserSettingsCubit, UserSettingsState, UserPreferences>(
        selector: (UserSettingsState state) => state.userPreferences,
        builder: (BuildContext context, UserPreferences preferences) {
          final List<QuickAccessItem> items = QuickAccessItem.resolveAll(
            registry: _kRouteRegistry,
            preferences: preferences,
            context: context,
          );

          if (items.isEmpty) {
            return const SizedBox.shrink();
          }

          return Column(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              HomeSectionHeader(title: LocaleKeys.quick_access.tr()),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) =>
                    Row(
                      spacing: 12,
                      children: items
                          .map(
                            (QuickAccessItem item) => Expanded(
                              child: QuickAction(
                                icon: item.icon,
                                title: item.title,
                                onTap: item.onTap,
                              ),
                            ),
                          )
                          .toList(),
                    ),
              ),
            ],
          );
        },
      );
}
