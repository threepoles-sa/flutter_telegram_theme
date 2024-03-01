import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:salon_template/widgets/reservation_purchase_shimmer_card.dart';
import 'package:shimmer/shimmer.dart';

@RoutePage()
class ServicesManagementView extends StatefulWidget {
  const ServicesManagementView({super.key});

  @override
  State<ServicesManagementView> createState() => _ServicesManagementViewState();
}

class _ServicesManagementViewState extends State<ServicesManagementView>
    with TickerProviderStateMixin {
  late TabController tabController = TabController(length: 2, vsync: this);

  Widget reorderLines(int index) => ReorderableDragStartListener(
        index: index,
        child: const Padding(
          padding: EdgeInsetsDirectional.only(start: 12),
          child: Center(
            child: Icon(
              Icons.drag_handle_rounded,
              color: kGrayColor,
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

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final Size size = MediaQuery.of(context).size;
    final StackRouter appRouter = context.appRouter;
    final AppServices appServices = GetIt.I<AppServices>();
    final UserPreferences userPreferences = appServices.userPreferences;
    final Salon salon = appServices.salon!;
    const EdgeInsets cardPadding =
        EdgeInsets.symmetric(vertical: 8, horizontal: 12);
    const EdgeInsetsGeometry horizontalPadding =
        EdgeInsets.symmetric(horizontal: 12);
    final String languageCode = context.languageCode;
    final bool isRtl = context.isRtl;
    final GlobalKey<State<StatefulWidget>> serviceGridKey = GlobalKey();
    final GlobalKey<State<StatefulWidget>> serviceGroupGridKey = GlobalKey();

    final ScrollController servicesGroupsController = ScrollController();
    final ScrollController servicesController = ScrollController();
    final BoxConstraints titleConstraints = BoxConstraints(
      maxWidth: size.width / 2,
    );

    TabBar tabBar(int index) => TabBar(
          isScrollable: false,
          controller: tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          splashFactory: NoSplash.splashFactory,
          overlayColor: MaterialStateProperty.all<Color>(kTransparent),
          labelStyle: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          unselectedLabelColor: kGrayColor,
          indicatorColor: kGrayColor,
          labelColor: kWhiteColor,
          indicator: kContainerDecoration.copyWith(
            color: kPrimaryColor,
            borderRadius: isRtl
                ? BorderRadius.horizontal(
                    left: index == 1
                        ? const Radius.circular(kRadius)
                        : Radius.zero,
                    right: index == 0
                        ? const Radius.circular(kRadius)
                        : Radius.zero,
                  )
                : BorderRadius.horizontal(
                    left: index == 1
                        ? Radius.zero
                        : const Radius.circular(kRadius),
                    right: index == 0
                        ? Radius.zero
                        : const Radius.circular(kRadius),
                  ),
          ),
          dividerColor: kTransparent,
          tabs: <Widget>[
            Tab(text: LocaleKeys.services.tr()),
            Tab(text: LocaleKeys.services_packages.tr()),
          ],
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: BlocProvider<ServicesManagementCubit>(
        create: (BuildContext context) {
          final ServicesManagementCubit cubit = ServicesManagementCubit(
            appServices: appServices,
            appSettingsCache: AppSettingsCache(
              GetIt.I.get<CacheBase>(),
              userId: appServices.user!.id,
            ),
            servicesRepository: ServicesRepository(
              apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
              salonId: salon.id,
              userId: appServices.user!.id,
              isUserSpecialist: appServices.user?.isSpecialist ?? true,
            ),
            serviceTypes: <ServiceType>[],
            availableServiceTypes: <ServiceType>[],
            selectedServices: <Service>[],
            selectedServicePackages: <ServicesPackage>[],
            // selectedServices: <Service>[
            //   Service(
            //     serviceTypeId: 'serviceTypeId',
            //     id: '1',
            //     nameEn: 'service',
            //     nameAr: 'خدمة',
            //     price: 10,
            //     orderCount: 1,
            //     imgUrl:
            //         'https://img.freepik.com/premium-vector/barbershop-logo-design_304830-106.jpg?w=826',
            //   ),
            //   Service(
            //     serviceTypeId: 'serviceTypeId1',
            //     id: '2',
            //     nameEn: 'service1',
            //     nameAr: 'خدمة1',
            //     price: 10,
            //     orderCount: 1,
            //   ),
            //   Service(
            //     serviceTypeId: 'serviceTypeId2',
            //     id: '3',
            //     nameEn: 'service2',
            //     nameAr: 'خدمة2',
            //     price: 10,
            //     orderCount: 1,
            //   ),
            //   Service(
            //     serviceTypeId: 'serviceTypeId3',
            //     id: '4',
            //     nameEn: 'service3',
            //     nameAr: 'خدمة3',
            //     price: 10,
            //     orderCount: 1,
            //   ),
            //   Service(
            //     serviceTypeId: 'serviceTypeId4',
            //     id: '5',
            //     nameEn: 'service4',
            //     nameAr: 'خدمة4',
            //     price: 10,
            //     orderCount: 1,
            //   ),
            //   Service(
            //     serviceTypeId: 'serviceTypeId5',
            //     id: '6',
            //     nameEn: 'service5',
            //     nameAr: 'خدمة5',
            //     price: 10,
            //     orderCount: 1,
            //   ),
            //   Service(
            //     serviceTypeId: 'serviceTypeId6',
            //     id: '7',
            //     nameEn: 'service6',
            //     nameAr: 'خدمة6',
            //     price: 10,
            //     orderCount: 1,
            //   ),
            // ],
            // selectedServicePackages: <ServicesPackage>[
            //   ServicesPackage(
            //     id: '1',
            //     nameEn: 'Package1',
            //     nameAr: 'باقة1',
            //     price: 25,
            //     orderCount: 1,
            //     services: <Service>[
            //       Service(
            //         serviceTypeId: 'serviceTypeId',
            //         id: '1',
            //         nameEn: 'service',
            //         nameAr: 'خدمة',
            //         price: 10,
            //         orderCount: 1,
            //         imgUrl:
            //             'https://img.freepik.com/premium-vector/barbershop-logo-design_304830-106.jpg?w=826',
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId1',
            //         id: '2',
            //         nameEn: 'service1',
            //         nameAr: 'خدمة1',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId2',
            //         id: '3',
            //         nameEn: 'service2',
            //         nameAr: 'خدمة2',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //     ],
            //   ),
            //   ServicesPackage(
            //     id: '2',
            //     nameEn: 'Package2',
            //     nameAr: 'باقة2',
            //     price: 25,
            //     orderCount: 1,
            //     services: <Service>[
            //       Service(
            //         serviceTypeId: 'serviceTypeId4',
            //         id: '4',
            //         nameEn: 'service4',
            //         nameAr: 'خدمة4',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId5',
            //         id: '5',
            //         nameEn: 'service5',
            //         nameAr: 'خدمة5',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId6',
            //         id: '6',
            //         nameEn: 'service6',
            //         nameAr: 'خدمة6',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //     ],
            //   ),
            //   ServicesPackage(
            //     id: '3',
            //     nameEn: 'Package3',
            //     nameAr: 'باقة3',
            //     price: 25,
            //     orderCount: 1,
            //     services: <Service>[
            //       Service(
            //         serviceTypeId: 'serviceTypeId',
            //         id: '1',
            //         nameEn: 'service',
            //         nameAr: 'خدمة',
            //         price: 10,
            //         orderCount: 1,
            //         imgUrl:
            //             'https://img.freepik.com/premium-vector/barbershop-logo-design_304830-106.jpg?w=826',
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId1',
            //         id: '2',
            //         nameEn: 'service1',
            //         nameAr: 'خدمة1',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId2',
            //         id: '3',
            //         nameEn: 'service2',
            //         nameAr: 'خدمة2',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //     ],
            //   ),
            //   ServicesPackage(
            //     id: '4',
            //     nameEn: 'Package4',
            //     nameAr: 'باقة4',
            //     price: 25,
            //     orderCount: 1,
            //     services: <Service>[
            //       Service(
            //         serviceTypeId: 'serviceTypeId4',
            //         id: '4',
            //         nameEn: 'service4',
            //         nameAr: 'خدمة4',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId5',
            //         id: '5',
            //         nameEn: 'service5',
            //         nameAr: 'خدمة5',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //       Service(
            //         serviceTypeId: 'serviceTypeId6',
            //         id: '6',
            //         nameEn: 'service6',
            //         nameAr: 'خدمة6',
            //         price: 10,
            //         orderCount: 1,
            //       ),
            //     ],
            //   ),
            // ],
          );
          cubit.init();

          tabController.animation!.addListener(() {
            if (tabController.animation != null) {
              cubit.onTabChanged((tabController.animation!.value).round());
            }
          });

          return cubit;
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.services_and_packages.tr()),
            bottom: PreferredSize(
              preferredSize: tabBar(0).preferredSize,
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
                  child: tabBar(state.tabIndex),
                ),
              ),
            ),
          ),
          body: BlocBuilder<ServicesManagementCubit, ServicesManagementState>(
            buildWhen: (
              ServicesManagementState previous,
              ServicesManagementState current,
            ) =>
                previous.moduleStatus != current.moduleStatus,
            builder: (BuildContext context, ServicesManagementState state) =>
                state.moduleStatus.isLoading
                    ? ListView.builder(
                        itemCount: 10,
                        itemBuilder: (BuildContext context, int index) =>
                            CustomListTile(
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
                            width: 80,
                            height: 80,
                            radius: BorderRadius.circular(200),
                          ),
                        ),
                      )
                    : Stack(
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
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Flexible(
                                        child: ReorderableListView(
                                          key: serviceGridKey,
                                          scrollController: servicesController,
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
                                              .read<ServicesManagementCubit>()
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
                                                        state.selectedServices
                                                            .indexOf(
                                                          service,
                                                        ),
                                                      ),
                                                    Flexible(
                                                      child: CustomListTile(
                                                        selectable: false,
                                                        padding: cardPadding,
                                                        title: ConstrainedBox(
                                                          constraints:
                                                              titleConstraints,
                                                          child: Text(
                                                            service.getName(
                                                              languageCode,
                                                            ),
                                                            textAlign:
                                                                TextAlign.start,
                                                            softWrap: true,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxLines: 2,
                                                            style: textTheme
                                                                .titleMedium,
                                                          ),
                                                        ),
                                                        subTitle1: Text(
                                                          '${service.price.toCurrency} ${LocaleKeys.sar.tr()}',
                                                          style: textTheme
                                                              .titleMedium
                                                              ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor400,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                        trailing:
                                                            isUserSpecialist
                                                                ? null
                                                                : Switch(
                                                                    value: service
                                                                        .enabled,
                                                                    onChanged: (
                                                                      bool
                                                                          value,
                                                                    ) =>
                                                                        context
                                                                            .read<ServicesManagementCubit>()
                                                                            .setServiceStatus(
                                                                              service,
                                                                              value,
                                                                            ),
                                                                  ),
                                                        onPress: () async {
                                                          if (!isUserSpecialist) {
                                                            appRouter.push(
                                                              ServiceEditingRoute(
                                                                availableServiceTypes:
                                                                    state
                                                                        .availableServiceTypes,
                                                                service:
                                                                    service,
                                                              ),
                                                            );
                                                          }
                                                        },
                                                        leadingHeight: 80,
                                                        image:
                                                            kServicePlaceholder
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
                                  return servicesPackages.isEmpty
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
                                              ),
                                            ],
                                          ),
                                        )
                                      : Column(
                                          children: <Widget>[
                                            Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                12,
                                                20,
                                                12,
                                                12,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys.services_packages
                                                        .tr(),
                                                    style:
                                                        textTheme.titleMedium,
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
                                            Flexible(
                                              child: ReorderableListView(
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
                                                                      .getName(
                                                                    languageCode,
                                                                  ),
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
                                                              subTitle1: Text(
                                                                '${servicePackage.price.toCurrency} ${LocaleKeys.sar.tr()}',
                                                                style: textTheme
                                                                    .titleMedium
                                                                    ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor400,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                ),
                                                              ),
                                                              trailing:
                                                                  isUserSpecialist
                                                                      ? null
                                                                      : Switch(
                                                                          value:
                                                                              servicePackage.enabled,
                                                                          onChanged: (
                                                                            bool
                                                                                value,
                                                                          ) =>
                                                                              context.read<ServicesManagementCubit>().setServicePackageStatus(
                                                                                    servicePackage,
                                                                                    value,
                                                                                  ),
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
                                                                    ),
                                                                  );
                                                                }
                                                              },
                                                              leadingHeight: 80,
                                                              image:
                                                                  kServicePlaceholder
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
                                  onPressed: () async {
                                    isServicesTab
                                        ? appRouter.push(
                                            ServiceEditingRoute(
                                              availableServiceTypes:
                                                  state.serviceTypes,
                                            ),
                                          )
                                        : appRouter.push(
                                            ServicesPackageEditingRoute(
                                              availableServices:
                                                  state.selectedServices,
                                            ),
                                          );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      isServicesTab
                                          ? LocaleKeys.add_new_service.tr()
                                          : LocaleKeys.add_new_services_group
                                              .tr(),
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
