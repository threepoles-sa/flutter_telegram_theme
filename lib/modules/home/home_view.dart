import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_widgets.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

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
          actions: <Widget>[
            // Notifications icon
            InkWell(
              onTap: () {
                // Handle notifications tap
              },
              child: Container(
                margin: const EdgeInsetsDirectional.only(end: 24),
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: colors.primary.withValues(alpha: 0.66),
                ),
                child: SvgPicture.asset(
                  AppStrings.notificationsIcon,
                  colorFilter: ColorFilter.mode(
                    colors.onPrimary,
                    BlendMode.srcIn,
                  ),
                  width: 16,
                  height: 16,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (BuildContext context, HomeState state) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                HomeProfileCompletionCard(
                  progress: state.profileCompletion,
                  badgeText: state.profileBadgeText,
                ),
                const SizedBox(height: 16),
                HomePromoCarousel(banners: state.promoBanners),
                const SizedBox(height: 16),
                HomeSummarySection(items: state.summaryItems),
                const SizedBox(height: 16),
                HomeUnreadMessagesCard(unreadCount: state.unreadMessagesCount),
                const SizedBox(height: 16),
                HomePerformanceSection(series: state.performanceSeries),
                const SizedBox(height: 16),
                HomeRevenueSection(series: state.revenueSeries),
                const SizedBox(height: 16),
                const HomeReservationsSection(),
                const SizedBox(height: 16),
                HomeUpcomingAppointmentsSection(
                  items: state.upcomingAppointments,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
