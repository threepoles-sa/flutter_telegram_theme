import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class ServicesManagementView extends StatefulWidget {
  /// Callback function to be called when the services or packages are changed
  final Function()? onServicesChanged;

  const ServicesManagementView({this.onServicesChanged, super.key});

  @override
  State<ServicesManagementView> createState() => _ServicesManagementViewState();
}

class _ServicesManagementViewState extends State<ServicesManagementView>
    with TickerProviderStateMixin {
  late TabController tabController = TabController(length: 2, vsync: this);
  final GlobalKey<State<StatefulWidget>> serviceGridKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> serviceGroupGridKey = GlobalKey();

  final ScrollController servicesGroupsController = ScrollController();
  final ScrollController servicesController = ScrollController();
  final AppServices appServices = GetIt.I<AppServices>();

  late Salon salon;
  late User user;
  late bool isUserSpecialist;
  final EdgeInsets cardPadding =
      const EdgeInsets.symmetric(vertical: 8, horizontal: 12);
  final EdgeInsetsGeometry horizontalPadding =
      const EdgeInsets.symmetric(horizontal: 12);

  @override
  void initState() {
    super.initState();
    salon = appServices.salon ?? kNullSalon;
    user = appServices.user ?? kNullUser;
    isUserSpecialist = !user.role.isAdmin;
  }

  Widget reorderLines(int index) => ReorderableDragStartListener(
        index: index,
        child: const Padding(
          padding: EdgeInsetsDirectional.only(start: 12),
          child: Center(
            child: Icon(
              Icons.drag_handle_rounded,
              color: kBlackColor900,
            ),
          ),
        ),
      );

  Widget proxyDecorator(Widget child, int index, Animation<double> animation) =>
      AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? child) {
          final double animValue = Curves.easeInOut.transform(animation.value);
          final double scale = lerpDouble(1, 1.002, animValue) ?? 0;
          return Transform.scale(
            scale: scale,
            // Create a Card based on the color and the content of the dragged one
            // and set its elevation to the animated value.
            child: child ?? kEmptyWidget,
          );
        },
        child: child,
      );

  Widget getShimmerBox({
    double width = 80,
    double height = 20,
    BorderRadius radius = const BorderRadius.all(Radius.circular(6)),
  }) =>
      Shimmer.fromColors(
        baseColor: kBlackColor,
        highlightColor: Colors.white,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: kWhiteColor.withOpacity(0.04),
            borderRadius: radius,
          ),
        ),
      );

  bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
        action: FunctionAction.other,
        showSheet: true,
        context: context,
      );

  TabBar tabBar(int index, bool isRtl) => TabBar(
        isScrollable: false,
        controller: tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all<Color>(kTransparent),
        labelStyle: context.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        unselectedLabelColor: kBlackColor900,
        indicatorColor: kBlackColor900,
        labelColor: kWhiteColor,
        indicator: kContainerDecoration.copyWith(
          color: kPrimaryColor,
          borderRadius: isRtl
              ? BorderRadius.horizontal(
                  left:
                      index == 1 ? const Radius.circular(kRadius) : Radius.zero,
                  right:
                      index == 0 ? const Radius.circular(kRadius) : Radius.zero,
                )
              : BorderRadius.horizontal(
                  left:
                      index == 1 ? Radius.zero : const Radius.circular(kRadius),
                  right:
                      index == 0 ? Radius.zero : const Radius.circular(kRadius),
                ),
        ),
        dividerColor: kTransparent,
        tabs: <Widget>[
          Tab(text: LocaleKeys.services.tr()),
          Tab(text: LocaleKeys.services_packages.tr()),
        ],
      );

  Widget loadingWidget() => ListView.builder(
        itemCount: 10,
        itemBuilder: (BuildContext context, int index) => CustomListTile(
          selectable: false,
          padding: cardPadding,
          title: getShimmerBox(),
          subTitle1: getShimmerBox(),
          trailingWidth: 60,
          trailingHeight: 40,
          leadingHeight: 80,
          leadingWidth: 80,
          leading: // Specialist image
              getShimmerBox(
            width: 70,
            height: 70,
            radius: BorderRadius.circular(200),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final Size size = MediaQuery.of(context).size;
    final StackRouter appRouter = context.appRouter;
    final bool isRtl = context.isRtl;
    final BoxConstraints titleConstraints = BoxConstraints(
      maxWidth: size.width / 2,
    );

    return Container(
      decoration: kLinearGradientDecoration,
      child: MultiBlocProvider(
        providers: <BlocProvider>[
          BlocProvider<ServicesManagementCubit>(
            create: (BuildContext context) {
              final ServicesManagementCubit cubit = ServicesManagementCubit(
                userSettingsCubit: GetIt.I<UserSettingsCubit>(),
                appSettingsCache: AppSettingsCache(
                  GetIt.I.get<CacheBase>(),
                  userId: appServices.user!.id,
                ),
                servicesRepository: ServicesRepository(
                  apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
                  salonId: salon.id,
                  userId: appServices.user!.id,
                ),
                isDemoMode: salon.status.isDemo,
              );
              cubit.init(GetIt.I<UserSettingsCubit>().state.userPreferences);

              if (!GetIt.I.isRegistered<ServicesManagementCubit>()) {
                GetIt.I.registerSingleton<ServicesManagementCubit>(cubit);
              }

              tabController.animation!.addListener(() {
                if (tabController.animation != null) {
                  cubit.onTabChanged((tabController.animation!.value).round());
                }
              });

              return cubit;
            },
          ),
          BlocProvider<UserSettingsCubit>.value(
            value: GetIt.I<UserSettingsCubit>(),
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.services_and_packages.tr()),
            bottom: PreferredSize(
              preferredSize: tabBar(0, isRtl).preferredSize,
              child:
                  BlocBuilder<ServicesManagementCubit, ServicesManagementState>(
                buildWhen: (
                  ServicesManagementState previous,
                  ServicesManagementState current,
                ) =>
                    previous.tabIndex != current.tabIndex,
                builder:
                    (BuildContext context, ServicesManagementState state) =>
                        Container(
                  margin: horizontalPadding,
                  decoration: kContainerDecoration.copyWith(
                    color: kWhiteColor,
                  ),
                  child: tabBar(state.tabIndex, isRtl),
                ),
              ),
            ),
          ),
          body: BlocSelector<UserSettingsCubit, UserSettingsState,
              Tuple2<UserPreferences, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple2<UserPreferences, Currency?>(
              state.userPreferences,
              state.salonSettings?.currency,
            ),
            builder: (
              BuildContext context,
              Tuple2<UserPreferences, Currency?> settings,
            ) {
              final UserPreferences userPreferences = settings.value1;
              final String currency =
                  settings.value2?.symbol ?? settings.value2?.code ?? '';

              return BlocBuilder<ServicesManagementCubit,
                  ServicesManagementState>(
                buildWhen: (
                  ServicesManagementState previous,
                  ServicesManagementState current,
                ) =>
                    previous.moduleStatus != current.moduleStatus,
                builder:
                    (BuildContext context, ServicesManagementState state) =>
                        Stack(
                  children: <Widget>[
                    TabBarView(
                      controller: tabController,
                      children: <Widget>[
                        // Services
                        BlocBuilder<ServicesManagementCubit,
                            ServicesManagementState>(
                          buildWhen: (
                            ServicesManagementState previous,
                            ServicesManagementState current,
                          ) =>
                              previous.selectedServices !=
                              current.selectedServices,
                          builder: (
                            BuildContext context,
                            ServicesManagementState state,
                          ) {
                            final List<Service> services =
                                state.selectedServices;
                            return Column(
                              children: <Widget>[
                                // Services list title
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    20,
                                    12,
                                    12,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        LocaleKeys.the_services
                                            .tr()
                                            .capitalizeFirst,
                                        style: textTheme.titleMedium,
                                      ),

                                      // Services count
                                      Text(
                                        '(${services.length})',
                                        style: textTheme.titleSmall?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Services list
                                Flexible(
                                  child: state.moduleStatus.isLoading
                                      ? loadingWidget()
                                      : services.isEmpty &&
                                              !state.moduleStatus.isLoading
                                          ? Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12.0,
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys
                                                        .empty_service_message
                                                        .tr(),
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kGrayColor500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : ReorderableListView(
                                              key: serviceGridKey,
                                              scrollController:
                                                  servicesController,
                                              padding: const EdgeInsets.only(
                                                bottom: 120,
                                              ),
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              shrinkWrap: true,
                                              dragStartBehavior:
                                                  DragStartBehavior.start,
                                              // padding: listPadding,
                                              buildDefaultDragHandles: false,
                                              onReorder: context
                                                  .read<
                                                      ServicesManagementCubit>()
                                                  .onReorderServices,
                                              proxyDecorator: proxyDecorator,
                                              children: services
                                                  .map(
                                                    (Service service) => Row(
                                                      key: ValueKey<String>(
                                                        service.id,
                                                      ),
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: <Widget>[
                                                        if (userPreferences
                                                                .servicesOrderOption ==
                                                            ServicesOrderOption
                                                                .custom)
                                                          reorderLines(
                                                            state
                                                                .selectedServices
                                                                .indexOf(
                                                              service,
                                                            ),
                                                          ),
                                                        Flexible(
                                                          child: CustomListTile(
                                                            selectable: false,
                                                            padding:
                                                                cardPadding,
                                                            title:
                                                                ConstrainedBox(
                                                              constraints:
                                                                  titleConstraints,
                                                              child: Text(
                                                                service.name,
                                                                textAlign:
                                                                    TextAlign
                                                                        .start,
                                                                softWrap: true,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                maxLines: 2,
                                                                style: textTheme
                                                                    .titleMedium,
                                                              ),
                                                            ),
                                                            subTitle1: Align(
                                                              alignment:
                                                                  AlignmentDirectional
                                                                      .centerStart,
                                                              child: MoneyText(
                                                                currency:
                                                                    currency,
                                                                value: service
                                                                    .price,
                                                                valueStyle: textTheme
                                                                    .titleMedium
                                                                    ?.copyWith(
                                                                  color:
                                                                      kBlackColor900,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                ),
                                                              ),
                                                            ),
                                                            trailing:
                                                                isUserSpecialist
                                                                    ? null
                                                                    : Switch(
                                                                        value: service
                                                                            .isActive,
                                                                        onChanged: (
                                                                          bool
                                                                              value,
                                                                        ) =>
                                                                            isFunctionActionAccessible()
                                                                                ? context.read<ServicesManagementCubit>().setServiceStatus(
                                                                                      service,
                                                                                      value,
                                                                                    )
                                                                                : null,
                                                                      ),
                                                            onPress: () async {
                                                              if (!isUserSpecialist) {
                                                                await appRouter
                                                                    .push(
                                                                  ServiceEditingRoute(
                                                                    service:
                                                                        service,
                                                                    onServiceUpdated:
                                                                        (
                                                                      Service?
                                                                          service,
                                                                    ) {
                                                                      if (service !=
                                                                          null) {
                                                                        context
                                                                            .read<ServicesManagementCubit>()
                                                                            .updateService(
                                                                              service,
                                                                            );
                                                                        widget
                                                                            .onServicesChanged
                                                                            ?.call();
                                                                      }
                                                                    },
                                                                  ),
                                                                );
                                                              }
                                                            },
                                                            leadingHeight: 80,
                                                            image: service
                                                                    .imgUrl
                                                                    .isNotBlank
                                                                ? CachedNetworkImageProvider(
                                                                    service
                                                                        .imgUrl!,
                                                                  )
                                                                : kServicePlaceholder
                                                                    .image,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  )
                                                  .toList(),
                                            ),
                                ),
                              ],
                            );
                          },
                        ),

                        // Service packages
                        BlocBuilder<ServicesManagementCubit,
                            ServicesManagementState>(
                          buildWhen: (
                            ServicesManagementState previous,
                            ServicesManagementState current,
                          ) =>
                              previous.selectedServicePackages !=
                              current.selectedServicePackages,
                          builder: (
                            BuildContext context,
                            ServicesManagementState state,
                          ) {
                            final List<ServicesPackage> servicesPackages =
                                state.selectedServicePackages;
                            return servicesPackages.isEmpty &&
                                    !state.moduleStatus.isLoading
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys
                                              .empty_service_package_message
                                              .tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kGrayColor500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Column(
                                    children: <Widget>[
                                      // Services packages list title
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          12,
                                          20,
                                          12,
                                          12,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Text(
                                              LocaleKeys.services_packages.tr(),
                                              style: textTheme.titleMedium,
                                            ),

                                            // Services count
                                            Text(
                                              '(${servicesPackages.length})',
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Services packages list
                                      Flexible(
                                        child: state.moduleStatus.isLoading
                                            ? loadingWidget()
                                            : ReorderableListView(
                                                key: serviceGroupGridKey,
                                                padding: const EdgeInsets.only(
                                                  bottom: 120,
                                                ),
                                                scrollController:
                                                    servicesGroupsController,
                                                physics:
                                                    const BouncingScrollPhysics(),
                                                shrinkWrap: true,
                                                dragStartBehavior:
                                                    DragStartBehavior.start,
                                                // padding: listPadding,
                                                buildDefaultDragHandles: false,
                                                proxyDecorator: proxyDecorator,
                                                onReorder: context
                                                    .read<
                                                        ServicesManagementCubit>()
                                                    .onReorderServicesPackages,
                                                children: servicesPackages
                                                    .map(
                                                      (
                                                        ServicesPackage
                                                            servicePackage,
                                                      ) =>
                                                          Row(
                                                        key: ValueKey<String>(
                                                          servicePackage.id,
                                                        ),
                                                        children: <Widget>[
                                                          if (userPreferences
                                                                  .servicesOrderOption ==
                                                              ServicesOrderOption
                                                                  .custom)
                                                            reorderLines(
                                                              servicesPackages
                                                                  .indexOf(
                                                                servicePackage,
                                                              ),
                                                            ),
                                                          Flexible(
                                                            child:
                                                                CustomListTile(
                                                              selectable: false,
                                                              padding:
                                                                  cardPadding,
                                                              elevation: 0,
                                                              title:
                                                                  ConstrainedBox(
                                                                constraints:
                                                                    titleConstraints,
                                                                child: Text(
                                                                  servicePackage
                                                                      .name,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .start,
                                                                  softWrap:
                                                                      true,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  maxLines: 2,
                                                                  style: textTheme
                                                                      .titleMedium,
                                                                ),
                                                              ),
                                                              subTitle1: Align(
                                                                alignment:
                                                                    AlignmentDirectional
                                                                        .centerStart,
                                                                child:
                                                                    MoneyText(
                                                                  currency:
                                                                      currency,
                                                                  value:
                                                                      servicePackage
                                                                          .price,
                                                                  valueStyle: textTheme
                                                                      .titleMedium
                                                                      ?.copyWith(
                                                                    color:
                                                                        kBlackColor900,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ),
                                                              trailing:
                                                                  isUserSpecialist
                                                                      ? null
                                                                      : Switch(
                                                                          value:
                                                                              servicePackage.isActive,
                                                                          onChanged: (
                                                                            bool
                                                                                value,
                                                                          ) =>
                                                                              isFunctionActionAccessible()
                                                                                  ? context.read<ServicesManagementCubit>().setServicePackageStatus(
                                                                                        servicePackage,
                                                                                        value,
                                                                                      )
                                                                                  : null,
                                                                        ),
                                                              onPress: () {
                                                                if (!isUserSpecialist) {
                                                                  appRouter
                                                                      .push(
                                                                    ServicesPackageEditingRoute(
                                                                      availableServices:
                                                                          state
                                                                              .selectedServices,
                                                                      servicesPackage:
                                                                          servicePackage,
                                                                      onPackageUpdated:
                                                                          (
                                                                        ServicesPackage?
                                                                            value,
                                                                      ) {
                                                                        if (value !=
                                                                            null) {
                                                                          context
                                                                              .read<ServicesManagementCubit>()
                                                                              .updateServicePackage(
                                                                                value,
                                                                              );

                                                                          widget
                                                                              .onServicesChanged
                                                                              ?.call();
                                                                        }
                                                                      },
                                                                    ),
                                                                  );
                                                                }
                                                              },
                                                              leadingHeight: 80,
                                                              image: servicePackage
                                                                      .imgUrl
                                                                      .isNotBlank
                                                                  ? CachedNetworkImageProvider(
                                                                      servicePackage
                                                                          .imgUrl!,
                                                                    )
                                                                  : kServicePlaceholder
                                                                      .image,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                      ),
                                    ],
                                  );
                          },
                        ),
                      ],
                    ),

                    // Add service button
                    Container(
                      margin: const EdgeInsets.all(12),
                      alignment: Alignment.bottomCenter,
                      child: BlocBuilder<ServicesManagementCubit,
                          ServicesManagementState>(
                        buildWhen: (
                          ServicesManagementState previous,
                          ServicesManagementState current,
                        ) =>
                            previous.tabIndex != current.tabIndex,
                        builder: (
                          BuildContext context,
                          ServicesManagementState state,
                        ) {
                          final bool isServicesTab = state.tabIndex == 0;
                          return ElevatedButton(
                            onPressed: () async => isFunctionActionAccessible()
                                ? isServicesTab
                                    ? appRouter.push(
                                        ServiceEditingRoute(
                                          onServiceCreated: (Service? service) {
                                            if (service != null) {
                                              context
                                                  .read<
                                                      ServicesManagementCubit>()
                                                  .addNewService(service);
                                              widget.onServicesChanged?.call();
                                            }
                                          },
                                        ),
                                      )
                                    : appRouter.push(
                                        ServicesPackageEditingRoute(
                                          availableServices:
                                              state.selectedServices,
                                          onPackageCreated:
                                              (ServicesPackage? value) {
                                            if (value != null) {
                                              context
                                                  .read<
                                                      ServicesManagementCubit>()
                                                  .addNewServicePackage(
                                                    value,
                                                  );
                                              widget.onServicesChanged?.call();
                                            }
                                          },
                                        ),
                                      )
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Text(
                                isServicesTab
                                    ? LocaleKeys.add_new_service.tr()
                                    : LocaleKeys.add_new_services_package.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  color: kWhiteColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }
}
