import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_widgets.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:get_it/get_it.dart';

@RoutePage()
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return BlocProvider<HomeCubit>(
      create: (_) => HomeCubit()..loadHome(),
      child: Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          leadingWidth: 70,
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14),
            child: BlocBuilder<HomeCubit, HomeState>(
              buildWhen: (HomeState previous, HomeState current) =>
                  previous.user != current.user,
              builder: (BuildContext context, HomeState state) {
                final String? avatarUrl = state.user?.imgUrl;
                return avatarUrl.isNotBlank
                    ? CachedNetworkImage(
                        imageUrl: avatarUrl ?? '',
                        imageBuilder:
                            (
                              BuildContext context,
                              ImageProvider imageProvider,
                            ) => CircleAvatar(
                              radius: 20,
                              backgroundImage: imageProvider,
                            ),
                      )
                    : const Icon(Icons.account_circle);
              },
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
              BlocBuilder<HomeCubit, HomeState>(
                buildWhen: (HomeState previous, HomeState current) =>
                    previous.user != current.user,
                builder: (BuildContext context, HomeState state) {
                  final String userName = state.user?.name ?? '';
                  return Text(
                    userName,
                    style: const TextStyle(
                      color: kTealColor,
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  );
                },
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
            builder: (BuildContext context, HomeState state) => EasyRefresh.builder(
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
                triggerOffset: 68,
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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                children: <Widget>[
                  const HeaderLocator(),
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
                    builder: (BuildContext context, setupProgress) {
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
                        badgeText: state.profileBadgeText,
                        isSpecialistsCompleted: setupProgress.specialists,
                        isServicesCompleted: setupProgress.services,
                        isWorkingHoursCompleted: setupProgress.workingHours,
                        onEdit: () {
                          // Navigate to Lists tab and scroll to setup section
                          final TabsRouter? tabsRouter = GetIt.I
                              .getSafe<TabsRouter>();
                          if (tabsRouter != null) {
                            tabsRouter.setActiveIndex(3); // Lists view index

                            // Scroll to incomplete setup after navigation
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              final ListsCubit? listsCubit = GetIt.I
                                  .getSafe<ListsCubit>();
                              listsCubit?.scrollToIncompleteSetup(center: true);
                            });
                          }
                        },
                      );
                    },
                  ),
                  const Gap(16),

                  HomePromoCarousel(banners: state.promoBanners),
                  const Gap(16),

                  const HomeSummarySection(),
                  const Gap(16),

                  HomeUnreadMessagesCard(
                    unreadCount: state.unreadMessagesCount,
                  ),
                  const Gap(16),

                  const HomeRevenueSection(),
                  const Gap(16),

                  const HomeReservationsSection(),
                  const Gap(16),

                  HomeUpcomingAppointmentsSection(
                    items: state.upcomingAppointments,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
