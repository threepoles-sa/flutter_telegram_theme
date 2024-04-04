import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/cubit/specialists_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:shimmer/shimmer.dart';

@RoutePage()
class SpecialistsManagementView extends StatelessWidget {
  final bool isSetup;
  final Function()? onSpecialistAdded;

  const SpecialistsManagementView({
    super.key,
    this.isSetup = false,
    this.onSpecialistAdded,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.appRouter;
    final AppServices appServices = GetIt.I<AppServices>();
    final User currentUser = appServices.user!;
    final ScrollController scrollController = ScrollController();

    final bool isSalonInDemoMode = appServices.salon?.isInDemoMode ?? true;
    bool isDemoModeActivated() => appServices.isDemoActionAccessible(
          action: DemoAction.other,
          showSheet: true,
          context: context,
        );
    bool isSubscriptionExpired() =>
        !appServices.isSubscriptionActivated(context: context);

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.specialists.tr(),
          ),
        ),
        body: BlocProvider<SpecialistsManagementCubit>(
          create: (BuildContext context) => SpecialistsManagementCubit(
            UserRepository(
              salonId: appServices.salon!.id ?? '',
              userId: currentUser.id,
              apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
            ),
            isDemoMode: isSalonInDemoMode,
            isSetup: isSetup,
          ),
          child: Stack(
            children: <Widget>[
              BlocBuilder<SpecialistsManagementCubit,
                  SpecialistsManagementState>(
                buildWhen: (
                  SpecialistsManagementState previous,
                  SpecialistsManagementState current,
                ) =>
                    previous.moduleStatus != current.moduleStatus,
                builder: (
                  BuildContext context,
                  SpecialistsManagementState state,
                ) =>
                    Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: <Widget>[
                      // Specialists title & counter
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              LocaleKeys.all_specialists.tr(),
                              style: textTheme.titleMedium,
                            ),
                            Text(
                              '(${state.specialists.length})',
                              style: textTheme.titleMedium?.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Specialists list
                      Flexible(
                        child: BlocBuilder<SpecialistsManagementCubit,
                            SpecialistsManagementState>(
                          buildWhen: (
                            SpecialistsManagementState previous,
                            SpecialistsManagementState current,
                          ) =>
                              previous.moduleStatus != current.moduleStatus ||
                              previous.specialists != current.specialists,
                          builder: (
                            BuildContext context,
                            SpecialistsManagementState state,
                          ) =>
                              EasyRefresh.builder(
                            refreshOnStart: true,
                            scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                                BouncingScrollBehavior(),
                            scrollController: scrollController,
                            onRefresh: () async => context
                                .read<SpecialistsManagementCubit>()
                                .getAllSpecialists(),
                            header: ClassicHeader(
                              position: IndicatorPosition.locator,
                              showMessage: false,
                              safeArea: true,
                              clamping: true,
                              spacing: 0,
                              textBuilder: (
                                BuildContext context,
                                IndicatorState state,
                                String text,
                              ) =>
                                  Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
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
                              processedText:
                                  LocaleKeys.refreshed_successfully.tr(),
                            ),
                            childBuilder: (
                              BuildContext context,
                              ScrollPhysics physics,
                            ) =>
                                NestedScrollView(
                              physics: physics,
                              headerSliverBuilder: (
                                BuildContext context,
                                bool innerBoxIsScrolled,
                              ) =>
                                  <Widget>[
                                const HeaderLocator.sliver(
                                  clearExtent: false,
                                ),
                              ],
                              body: CustomScrollView(
                                physics: physics,
                                controller: scrollController,
                                slivers: <Widget>[
                                  state.moduleStatus.isLoading &&
                                          state.specialists.isEmpty
                                      ? ResponsiveSliverGridList(
                                          minItemWidth: kMinItemWidthRGL,
                                          maxItemsPerRow: kMaxItemsPerRowRGL,
                                          verticalGridSpacing:
                                              kVerticalGridSpacingRGL + 10,
                                          sliverChildBuilderDelegateOptions:
                                              kSliverChildBuilderDelegateOptionsRGL,
                                          verticalGridMargin:
                                              kVerticalGridMargin,
                                          horizontalGridMargin: 5,
                                          children: List<Widget>.generate(
                                            10,
                                            (int i) => CustomListTile(
                                              leadingHeight: 80,
                                              selectable: false,
                                              padding: EdgeInsets.zero,
                                              leading: Shimmer.fromColors(
                                                baseColor: kBlackColor,
                                                highlightColor: Colors.white,
                                                child: Container(
                                                  width: 80,
                                                  height: 80,
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withOpacity(
                                                      0.04,
                                                    ),
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ),
                                              title: Shimmer.fromColors(
                                                baseColor: kBlackColor,
                                                highlightColor: Colors.white,
                                                child: Container(
                                                  width: 80,
                                                  height: 20,
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withOpacity(
                                                      0.04,
                                                    ),
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                      Radius.circular(
                                                        6,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              subTitle1: Shimmer.fromColors(
                                                baseColor: kBlackColor,
                                                highlightColor: Colors.white,
                                                child: Container(
                                                  width: 80,
                                                  height: 20,
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withOpacity(
                                                      0.04,
                                                    ),
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                      Radius.circular(
                                                        6,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : ResponsiveSliverGridList(
                                          minItemWidth: kMinItemWidthRGL,
                                          maxItemsPerRow: kMaxItemsPerRowRGL,
                                          verticalGridSpacing:
                                              kVerticalGridSpacingRGL + 10,
                                          sliverChildBuilderDelegateOptions:
                                              kSliverChildBuilderDelegateOptionsRGL,
                                          verticalGridMargin:
                                              kVerticalGridMargin,
                                          horizontalGridMargin: 5,
                                          children: List<Widget>.generate(
                                              state.specialists.length,
                                              (int index) {
                                            final User specialist =
                                                state.specialists[index];

                                            return CustomListTile(
                                              leadingHeight: 80,
                                              selectable: false,
                                              padding: EdgeInsets.zero,
                                              image: specialist.imgUrl.isBlank
                                                  ? kPersonPlaceholder.image
                                                  : CachedNetworkImageProvider(
                                                      specialist.imgUrl ?? '',
                                                    ),
                                              imageWidget: specialist
                                                      .role.isSupervisor
                                                  ? Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                        5,
                                                      ),
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Image.asset(
                                                        AppStrings.crown,
                                                      ),
                                                    )
                                                  : null,
                                              title: Text(
                                                specialist.name,
                                                style: textTheme.titleMedium,
                                              ),
                                              subTitle1: Text(
                                                specialist.role.isSupervisor
                                                    ? LocaleKeys.supervisor.tr()
                                                    : LocaleKeys.specialist
                                                        .tr(),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor500,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              trailing:
                                                  currentUser.role
                                                              .isSupervisor ||
                                                          !currentUser
                                                              .role.isSpecialist
                                                      ? Switch(
                                                          value: specialist
                                                              .isActivated,
                                                          onChanged: (
                                                            bool? value,
                                                          ) =>
                                                              isSalonInDemoMode && !isDemoModeActivated()
                                                                  ? null
                                                                  : (!isSalonInDemoMode &&
                                                                          isSubscriptionExpired())
                                                                      ? null
                                                                      : context
                                                                          .read<
                                                                              SpecialistsManagementCubit>()
                                                                          .setSpecialistActiveStatus(
                                                                            context:
                                                                                context,
                                                                            index:
                                                                                index,
                                                                            isActive:
                                                                                value ?? false,
                                                                          ),
                                                        )
                                                      : null,
                                              onPress: () => appRouter
                                                  .push<User?>(
                                                    SpecialistDetailsRoute(
                                                      specialist: specialist,
                                                      onSpecialistUpdated: (
                                                        User specialist,
                                                      ) =>
                                                          context
                                                              .read<
                                                                  SpecialistsManagementCubit>()
                                                              .updateSpecialist(
                                                                specialist,
                                                              ),
                                                    ),
                                                  )
                                                  .then(
                                                    (User? value) => value ==
                                                            null
                                                        ? null
                                                        : context
                                                            .read<
                                                                SpecialistsManagementCubit>()
                                                            .updateSpecialist(
                                                              value,
                                                            ),
                                                  ),
                                            );
                                          }),
                                        ),
                                  const SliverToBoxAdapter(
                                    child: SizedBox(
                                      height: 70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Add new specialist button
              BlocBuilder<SpecialistsManagementCubit,
                  SpecialistsManagementState>(
                builder:
                    (BuildContext context, SpecialistsManagementState state) =>
                        Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: () async => isSalonInDemoMode && !isDemoModeActivated()
                            ? null
                            : (!isSalonInDemoMode && isSubscriptionExpired())
                                ? null
                                : await appRouter.push(
                                    SpecialistEditingRoute(
                                      onSpecialistAdded: (User? specialist) {
                                        if (specialist != null) {
                                          context
                                              .read<
                                                  SpecialistsManagementCubit>()
                                              .addNewSpecialist(specialist);
                                        }
                                        onSpecialistAdded?.call();
                                      },
                                    ),
                                  ),
                      child: Text(
                        LocaleKeys.add_new_specialist.tr(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
