import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/models/promo_resource.dart';
import 'package:salon_template/modules/home/widgets/home_widgets.dart';
import 'package:salon_template/modules/home/helpers/download_app_helper.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:salon_template/core/refresh/refresh_on_visibility_extension.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

@RoutePage()
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  void _triggerRefresh() {
    if (mounted) {
      _refreshController.callRefresh();
    }
  }

  late final HomeCubit _homeCubit;
  late final EasyRefreshController _refreshController;

  @override
  void initState() {
    super.initState();
    _refreshController = EasyRefreshController();
    _homeCubit = HomeCubit()..loadHome();
    
    // delegate toast logic to helper; it itself handles web check & once-per-session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showDownloadAppToast(context);
      }
    });
  }

  @override
  void onRefresh() {
    _refreshController.callRefresh();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _homeCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;
    final bool enableAppointments = PermissionHelper.hasPermission(
      PermissionKey.viewAppointments,
    );

    return MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<HomeCubit>.value(value: _homeCubit),
        BlocProvider<UserSettingsCubit>.value(
          value: GetIt.I<UserSettingsCubit>(),
        ),
      ],
      child: Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          leadingWidth: 70,
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14),
            child: BlocSelector<HomeCubit, HomeState, String?>(
              selector: (HomeState s) => s.user?.imgUrl,
              builder: (BuildContext context, String? avatarUrl) => Avatar(
                size: 32,
                imageUrl: avatarUrl,
                backgroundColor: colors.primary.withValues(alpha: 0.66),
                placeholder: Container(
                  color: colors.primary.withValues(alpha: 0.66),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
          title: Column(
            // spacing: 6,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Text(
                LocaleKeys.hello.tr(),
                style: theme.appBarTheme.titleTextStyle?.copyWith(
                  fontWeight: FontWeight.normal,
                  fontSize: 20,
                  height: 0.6,
                ),
              ),

              // User's name
              BlocSelector<HomeCubit, HomeState, String>(
                selector: (HomeState s) => s.user?.name ?? '',
                builder: (BuildContext context, String userName) => Text(
                  userName,
                  style: const TextStyle(
                    color: kTealColor,
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
          // actions: <Widget>[
          //   // Notifications icon
          //   InkWell(
          //     onTap: () {
          //       // Handle notifications tap
          //     },
          //     child: Container(
          //       margin: const EdgeInsetsDirectional.only(end: 24),
          //       padding: const EdgeInsets.all(10.0),
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(4),
          //         color: colors.primary.withValues(alpha: 0.66),
          //       ),
          //       child: SvgPicture.asset(
          //         AppStrings.notificationsIcon,
          //         colorFilter: ColorFilter.mode(
          //           colors.onPrimary,
          //           BlendMode.srcIn,
          //         ),
          //         width: 16,
          //         height: 16,
          //       ),
          //     ),
          //   ),
          // ],
        ),
        body: SafeArea(
          child: BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (HomeState previous, HomeState current) => false,
            builder: (BuildContext context, HomeState state) => EasyRefresh.builder(
              controller: _refreshController,
              key: const ValueKey('home_refresh'),
              refreshOnStart: false,
              resetAfterRefresh: true,
              callRefreshOverOffset: 100,
              scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                  const BouncingScrollBehavior(),
              header: ClassicHeader(
                position: IndicatorPosition.locator,
                showMessage: false,
                safeArea: true,
                clamping: false,
                spacing: 0,
                triggerOffset: 80,
                textBuilder:
                    (BuildContext context, IndicatorState state, String text) =>
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            text,
                            style: textTheme.titleMedium?.copyWith(
                              color: kDarkWhiteColor500,
                            ),
                          ),
                        ),
                dragText: LocaleKeys.pull_to_refresh.tr(),
                armedText: LocaleKeys.drop_to_refresh.tr(),
                readyText: LocaleKeys.refreshing.tr(),
                processingText: LocaleKeys.refreshing.tr(),
                processedText: LocaleKeys.refreshed_successfully.tr(),
                failedText: LocaleKeys.failed_refreshed.tr(),
                noMoreText: LocaleKeys.no_more_data.tr(),
                messageText: LocaleKeys.loading.tr(),
              ),
              onRefresh: () async {
                try {
                  await context.read<HomeCubit>().loadHome();
                  return IndicatorResult.success;
                } catch (_) {
                  return IndicatorResult.fail;
                }
              },
              childBuilder: (BuildContext ctx, ScrollPhysics physics) => ListView(
                physics: physics,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 50),
                children: <Widget>[
                  const HeaderLocator(),

                  // Setup card - only show if user has all 3 setup permissions and setup not completed
                  if (PermissionHelper.hasAllPermissions(<PermissionKey>[
                    PermissionKey.createService,
                    PermissionKey.addTeamMember,
                    PermissionKey.editWorkingHours,
                  ]))
                    BlocSelector<
                      ListsCubit,
                      ListsState,
                      ({
                        bool specialists,
                        bool services,
                        bool workingHours,
                        bool isDone,
                      })
                    >(
                      selector: (ListsState listsState) => (
                        specialists: listsState.isSpecialistsCompleted,
                        services: listsState.isServicesCompleted,
                        workingHours: listsState.isWorkingHoursCompleted,
                        isDone: listsState.isSalonSetupDone,
                      ),
                      builder:
                          (
                            BuildContext context,
                            ({
                              bool isDone,
                              bool services,
                              bool specialists,
                              bool workingHours,
                            })
                            setupProgress,
                          ) {
                            // Calculate progress
                            final double progress =
                                ((setupProgress.specialists ? 1 : 0) +
                                    (setupProgress.services ? 1 : 0) +
                                    (setupProgress.workingHours ? 1 : 0)) /
                                3.0;

                            // Hide if setup is done
                            if (setupProgress.isDone) {
                              return const SizedBox.shrink();
                            }

                            return HomeProfileCompletionCard(
                              progress: progress,
                              badgeText: context.select(
                                (HomeCubit c) => c.state.profileBadgeText,
                              ),
                              isSpecialistsCompleted: setupProgress.specialists,
                              isServicesCompleted: setupProgress.services,
                              isWorkingHoursCompleted:
                                  setupProgress.workingHours,
                              onEdit: () {
                                // Navigate to Lists tab and scroll to setup section
                                final TabsRouter? tabsRouter = GetIt.I
                                    .getSafe<TabsRouter>();
                                if (tabsRouter != null) {
                                  tabsRouter.setActiveIndex(
                                    3,
                                  ); // Lists view index

                                  // Scroll to incomplete setup after navigation
                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    final ListsCubit? listsCubit = GetIt.I
                                        .getSafe<ListsCubit>();
                                    listsCubit?.scrollToIncompleteSetup(
                                      center: true,
                                    );
                                  });
                                }
                              },
                            );
                          },
                    ),
                  const Gap(16),

                  // Promo banners
                  BlocSelector<HomeCubit, HomeState, List<PromoResource>>(
                    selector: (HomeState s) => s.promoBanners,
                    builder:
                        (BuildContext context, List<PromoResource> banners) =>
                            banners.isEmpty
                            ? kEmptyWidget
                            : Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: HomePromoCarousel(banners: banners),
                              ),
                  ),

                  const HomeQuickAccessSection(),
                  const Gap(16),

                  const HomeSummarySection(),
                  const Gap(16),

                  // Unread messages
                  // HomeUnreadMessagesCard(
                  //   unreadCount: state.unreadMessagesCount,
                  // ),
                  // const Gap(16),

                  // Purchases line chart
                  if (PremiumHelper.isPremiumUser) ...<Widget>[
                    const HomeMonthlyReportsSection(),
                    const Gap(16),
                  ],

                  // Upcoming appointments & reservations actions - only show if user has view appointments permission
                  // Revenue line chart
                  if (enableAppointments &&
                      PremiumHelper.isPremiumUser) ...<Widget>[
                    const HomeRevenueSection(),
                    const Gap(16),
                  ],

                  if (enableAppointments) ...<Widget>[
                    const HomeReservationsSection(),
                    const Gap(16),
                  ],

                  const HomePremiumSection(),
                  const Gap(16),

                  if (enableAppointments)
                    BlocSelector<
                      HomeCubit,
                      HomeState,
                      ({List<Reservation> items, bool isLoading})
                    >(
                      selector: (HomeState s) => (
                        items: s.upcomingAppointments,
                        isLoading: s.isLoadingAppointments,
                      ),
                      builder:
                          (
                            BuildContext context,
                            ({List<Reservation> items, bool isLoading}) val,
                          ) => HomeUpcomingAppointmentsSection(
                            items: val.items,
                            isLoading: val.isLoading,
                          ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).refreshOn(key: StaleKey.home, onRefresh: _triggerRefresh);
  }
}
