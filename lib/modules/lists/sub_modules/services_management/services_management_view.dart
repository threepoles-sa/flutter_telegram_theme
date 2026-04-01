import 'dart:math';
import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/services_package_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_bulk_editing/services_bulk_editing_view.dart';
import 'package:sharik_app_core/data/models/permission.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/services_excel_import_sheet.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:shimmer/shimmer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';
import 'package:salon_template/widgets/animated_switch.dart';
import 'package:salon_template/widgets/underline_tab.dart';
import 'package:salon_template/core/refresh/refresh_on_visibility_extension.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

part 'services_packages_tab.dart';
part 'services_tab.dart';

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

  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  late Salon salon;
  late User user;
  final EdgeInsets cardPadding = const EdgeInsets.symmetric(
    vertical: 8,
    horizontal: 12,
  );
  final EdgeInsetsGeometry horizontalPadding = const EdgeInsets.symmetric(
    horizontal: 12,
  );

  @override
  void initState() {
    super.initState();
    salon = appServices.salon ?? kNullSalon;
    user = appServices.user ?? kNullUser;

    // Analytics: view event
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.screenView,
        properties: <String, dynamic>{
          'item_name': 'services_management',
          'user_id': user.id,
          'salon_id': salon.id,
        },
      ),
    );
  }

  Widget reorderLines(int index) => ReorderableDragStartListener(
    index: index,
    child: const Padding(
      padding: EdgeInsetsDirectional.only(start: 12),
      child: Center(
        child: Icon(Icons.drag_handle_rounded, color: kBlackColor900),
      ),
    ),
  );

  Widget proxyDecorator(
    Widget child,
    int index,
    Animation<double> animation,
  ) => AnimatedBuilder(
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
  }) => Shimmer.fromColors(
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

  Widget loadingWidget() => ListView.builder(
    itemCount: 10,
    itemBuilder: (BuildContext context, int index) => CustomListTile(
      selectable: false,
      margin: cardPadding,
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
              );
              cubit.init(GetIt.I<UserSettingsCubit>().state.userPreferences);

              if (!GetIt.I.isRegistered<ServicesManagementCubit>()) {
                GetIt.I.registerSingleton<ServicesManagementCubit>(cubit);
              }

              tabController.animation!.addListener(() {
                if (tabController.animation != null) {
                  final int tabIndex = (tabController.animation!.value).round();
                  cubit.onTabChanged(tabIndex);

                  // Analytics: tab change
                  _eventSender?.addEvent(
                    AnalyticsEvent(
                      _eventTags.contentViewed,
                      properties: <String, dynamic>{
                        'item_name': tabIndex == 0
                            ? 'services_tab'
                            : 'services_packages_tab',
                        'action': 'tab_change',
                        'tab_index': tabIndex,
                        'user_id': user.id,
                        'salon_id': salon.id,
                      },
                    ),
                  );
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
            title: Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(LocaleKeys.services_and_packages.tr()),
            ),
            leading: NavigationHelper.buildBackButton(context),
            actions: <Widget>[
              BlocSelector<
                UserSettingsCubit,
                UserSettingsState,
                Tuple2<UserPreferences, Currency?>
              >(
                selector: (UserSettingsState s) =>
                    Tuple2(s.userPreferences, s.salonSettings?.currency),
                builder:
                    (
                      BuildContext context,
                      Tuple2<UserPreferences, Currency?> settings,
                    ) {
                      final UserPreferences userPreferences = settings.value1;
                      final String currencyCode = settings.value2?.code ?? '';

                      return BlocSelector<
                        ServicesManagementCubit,
                        ServicesManagementState,
                        Tuple2<List<Service>, List<ServicesPackage>>
                      >(
                        selector: (ServicesManagementState s) => Tuple2(
                          s.selectedServices,
                          s.selectedServicePackages,
                        ),
                        builder:
                            (
                              BuildContext context,
                              Tuple2<List<Service>, List<ServicesPackage>>
                              lists,
                            ) => Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: 12,
                              ),
                              child: IconButton(
                                onPressed: () => CustomBottomSheet.show(
                                  context,
                                  titleWidget: Text(
                                    LocaleKeys.options.tr(),
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  height: 480,
                                  widget: (BuildContext sheetContext) =>
                                      ServicesExcelImportSheet(
                                        currency: currencyCode,
                                        currentServices: lists.value1,
                                        currentPackages: lists.value2,
                                        onServicesImported:
                                            (
                                              List<Service> services,
                                            ) => appRouter.push(
                                              ServicesBulkEditingRoute(
                                                currency: currencyCode,
                                                initialServices: services,
                                                importMode: ImportMode.services,
                                                onSubmitted: () {
                                                  context
                                                      .read<
                                                        ServicesManagementCubit
                                                      >()
                                                      .getAllServices(
                                                        userPreferences,
                                                      );
                                                  widget.onServicesChanged
                                                      ?.call();
                                                },
                                              ),
                                            ),
                                        onPackagesImported:
                                            (
                                              List<ServicesPackage> packages,
                                            ) => appRouter.push(
                                              ServicesBulkEditingRoute(
                                                currency: currencyCode,
                                                initialPackages: packages,
                                                importMode: ImportMode.packages,
                                                onSubmitted: () {
                                                  context
                                                      .read<
                                                        ServicesManagementCubit
                                                      >()
                                                      .getAllServices(
                                                        userPreferences,
                                                      );
                                                  widget.onServicesChanged
                                                      ?.call();
                                                },
                                              ),
                                            ),
                                      ),
                                ),
                                icon: const Icon(Icons.more_vert_rounded),
                              ),
                            ),
                      );
                    },
              ),
            ],
            bottom: UnderlineTabs(
              controller: tabController,
              fillWidth: true,
              backgroundColor: kTransparent,
              slim: true,
              tabs: <String>[LocaleKeys.services, LocaleKeys.services_packages],
            ),
          ),
          body: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple2<UserPreferences, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple2<UserPreferences, Currency?>(
                  state.userPreferences,
                  state.salonSettings?.currency,
                ),
            builder: (BuildContext context, Tuple2<UserPreferences, Currency?> settings) {
              final UserPreferences userPreferences = settings.value1;
              final String currency = settings.value2?.code ?? '';

              return BlocBuilder<
                ServicesManagementCubit,
                ServicesManagementState
              >(
                buildWhen:
                    (
                      ServicesManagementState previous,
                      ServicesManagementState current,
                    ) => previous.moduleStatus != current.moduleStatus,
                builder: (BuildContext context, ServicesManagementState state) => Column(
                  children: <Widget>[
                    Expanded(
                      child: TabBarView(
                        controller: tabController,
                        children: <Widget>[
                          // Services tab
                          BlocBuilder<
                            ServicesManagementCubit,
                            ServicesManagementState
                          >(
                            buildWhen:
                                (
                                  ServicesManagementState previous,
                                  ServicesManagementState current,
                                ) =>
                                    previous.selectedServices !=
                                        current.selectedServices ||
                                    previous.selectedServicePackages !=
                                        current.selectedServicePackages ||
                                    previous.commonServices !=
                                        current.commonServices ||
                                    previous.moduleStatus !=
                                        current.moduleStatus,
                            builder:
                                (
                                  BuildContext context,
                                  ServicesManagementState state,
                                ) => ServicesTab(
                                  services: state.selectedServices,
                                  state: state,
                                  userPreferences: userPreferences,
                                  currency: currency,
                                  titleConstraints: titleConstraints,
                                  cardPadding: cardPadding,
                                  servicesController: servicesController,
                                  serviceGridKey: serviceGridKey,
                                  eventSender: _eventSender,
                                  eventTags: _eventTags,
                                  onServiceUpdated: (Service service) {
                                    context
                                        .read<ServicesManagementCubit>()
                                        .updateServiceInPackages(service);

                                    // Update services in ReservationManagementCubit
                                    if (GetIt.I
                                        .isRegistered<
                                          ReservationManagementCubit
                                        >()) {
                                      GetIt.I<ReservationManagementCubit>()
                                          .updateServiceInReservations(service);
                                    }

                                    widget.onServicesChanged?.call();
                                  },
                                  onServiceStatusChanged: (Service service) {
                                    context
                                        .read<ServicesManagementCubit>()
                                        .setServiceStatus(
                                          service,
                                          !service.isActive,
                                        );
                                    _eventSender?.addEvent(
                                      AnalyticsEvent(
                                        _eventTags.itemClicked,
                                        properties: <String, dynamic>{
                                          'item_name': 'service_status',
                                          'action': !service.isActive
                                              ? 'activate'
                                              : 'deactivate',
                                          'service_id': service.id,
                                          'user_id': user.id,
                                          'salon_id': salon.id,
                                        },
                                      ),
                                    );
                                  },
                                  onReorderServices: context
                                      .read<ServicesManagementCubit>()
                                      .onReorderServices,
                                  reorderLines: reorderLines,
                                  proxyDecorator: proxyDecorator,
                                  loadingWidget: loadingWidget(),
                                  appRouter: appRouter,
                                  onServicesChanged: widget.onServicesChanged,
                                ),
                          ),

                          // Services packages tab
                          BlocBuilder<
                            ServicesManagementCubit,
                            ServicesManagementState
                          >(
                            buildWhen:
                                (
                                  ServicesManagementState previous,
                                  ServicesManagementState current,
                                ) =>
                                    previous.selectedServices !=
                                        current.selectedServices ||
                                    previous.selectedServicePackages !=
                                        current.selectedServicePackages ||
                                    previous.moduleStatus !=
                                        current.moduleStatus,
                            builder:
                                (
                                  BuildContext context,
                                  ServicesManagementState state,
                                ) => ServicesPackagesTab(
                                  servicesPackages:
                                      state.selectedServicePackages,
                                  state: state,
                                  userPreferences: userPreferences,
                                  currency: currency,
                                  titleConstraints: titleConstraints,
                                  cardPadding: cardPadding,
                                  servicesGroupsController:
                                      servicesGroupsController,
                                  serviceGroupGridKey: serviceGroupGridKey,
                                  eventSender: _eventSender,
                                  eventTags: _eventTags,
                                  onPackageUpdated: (ServicesPackage package) {
                                    context
                                        .read<ServicesManagementCubit>()
                                        .updateServicePackage(package);

                                    // Update packages in ReservationManagementCubit
                                    if (GetIt.I
                                        .isRegistered<
                                          ReservationManagementCubit
                                        >()) {
                                      GetIt.I<ReservationManagementCubit>()
                                          .updateServicePackageInReservations(
                                            package,
                                          );
                                    }

                                    widget.onServicesChanged?.call();
                                  },
                                  onPackageStatusChanged:
                                      (ServicesPackage package) {
                                        context
                                            .read<ServicesManagementCubit>()
                                            .setServicePackageStatus(
                                              package,
                                              !package.isActive,
                                            );
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.itemClicked,
                                            properties: <String, dynamic>{
                                              'item_name':
                                                  'service_package_status',
                                              'action': !package.isActive
                                                  ? 'activate'
                                                  : 'deactivate',
                                              'package_id': package.id,
                                              'user_id': user.id,
                                              'salon_id': salon.id,
                                            },
                                          ),
                                        );
                                      },
                                  onReorderServicesPackages: context
                                      .read<ServicesManagementCubit>()
                                      .onReorderServicesPackages,
                                  reorderLines: reorderLines,
                                  proxyDecorator: proxyDecorator,
                                  loadingWidget: loadingWidget(),
                                  appRouter: appRouter,
                                  onServicesChanged: widget.onServicesChanged,
                                ).withPremiumOverlay(),
                          ),
                        ],
                      ),
                    ),

                    // Add service button
                    if (PermissionHelper.hasPermission(
                      PermissionKey.createService,
                    ))
                      SafeArea(
                        top: false,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                          alignment: Alignment.bottomCenter,
                          child: BlocBuilder<ServicesManagementCubit, ServicesManagementState>(
                            buildWhen:
                                (
                                  ServicesManagementState previous,
                                  ServicesManagementState current,
                                ) =>
                                    previous.tabIndex != current.tabIndex ||
                                    previous.selectedServices !=
                                        current.selectedServices ||
                                    previous.selectedServicePackages !=
                                        current.selectedServicePackages,
                            builder: (BuildContext context, ServicesManagementState state) {
                              final bool isServicesTab = state.tabIndex == 0;
                              return Row(
                                spacing: 12,
                                children: <Widget>[
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () async {
                                        final bool?
                                        didUpdate = await appRouter.push<bool>(
                                          ServicesBulkEditingRoute(
                                            currency: currency,
                                            initialServices:
                                                state.selectedServices,
                                            initialPackages:
                                                state.selectedServicePackages,
                                            onSubmitted: () {
                                              context
                                                  .read<
                                                    ServicesManagementCubit
                                                  >()
                                                  .getAllServices(
                                                    userPreferences,
                                                  );
                                              widget.onServicesChanged?.call();
                                            },
                                          ),
                                        );

                                        if (didUpdate == true && mounted) {
                                          await context
                                              .read<ServicesManagementCubit>()
                                              .getAllServices(userPreferences);
                                        }
                                      },
                                      child: Text(LocaleKeys.edit_all.tr()),
                                    ),
                                  ),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        // Analytics: add button click
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.itemClicked,
                                            properties: <String, dynamic>{
                                              'item_name': isServicesTab
                                                  ? 'add_service'
                                                  : 'add_service_package',
                                              'action': 'click',
                                              'user_id': user.id,
                                              'salon_id': salon.id,
                                            },
                                          ),
                                        );
                                        if (isFunctionActionAccessible()) {
                                          if (isServicesTab) {
                                            await appRouter.push(
                                              ServiceEditingRoute(
                                                onServiceCreated:
                                                    (Service? service) {
                                                      if (service != null) {
                                                        context
                                                            .read<
                                                              ServicesManagementCubit
                                                            >()
                                                            .addNewService(
                                                              service,
                                                            );
                                                        widget.onServicesChanged
                                                            ?.call();
                                                      }
                                                    },
                                              ),
                                            );
                                          } else {
                                            PremiumHelper.wrapMethodWithPremium(() {
                                              appRouter.push(
                                                ServicesPackageEditingRoute(
                                                  availableServices:
                                                      state.selectedServices,
                                                  onPackageCreated:
                                                      (ServicesPackage? value) {
                                                        if (value != null) {
                                                          context
                                                              .read<
                                                                ServicesManagementCubit
                                                              >()
                                                              .addNewServicePackage(
                                                                value,
                                                              );
                                                          widget
                                                              .onServicesChanged
                                                              ?.call();
                                                        }
                                                      },
                                                ),
                                              );
                                            }, context: context);
                                          }
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        child: Text(
                                          isServicesTab
                                              ? LocaleKeys.add_new_service.tr()
                                              : LocaleKeys
                                                    .add_new_services_package
                                                    .tr(),
                                          style: textTheme.titleMedium
                                              ?.copyWith(color: kWhiteColor),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ).refreshOn(key: StaleKey.services, onRefresh: _triggerRefresh).refreshOn(key: StaleKey.packages, onRefresh: _triggerRefresh);
  }

  @override
  void dispose() {
    tabController.dispose();
    servicesGroupsController.dispose();
    servicesController.dispose();
    super.dispose();
  }

  void _triggerRefresh() {
    final UserPreferences userPreferences =
        GetIt.I<UserSettingsCubit>().state.userPreferences;
    GetIt.I<ServicesManagementCubit>().getAllServices(userPreferences);
  }
}
