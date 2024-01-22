import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/widgets/CustomListTile.dart';

@RoutePage()
class ServicesManagementView extends StatefulWidget {
  const ServicesManagementView({super.key});

  @override
  State<ServicesManagementView> createState() => _ServicesManagementViewState();
}

class _ServicesManagementViewState extends State<ServicesManagementView>
    with TickerProviderStateMixin {
  late TabController tabController = TabController(length: 2, vsync: this);

  TabBar get tabBar => TabBar(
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
          borderRadius: BorderRadius.horizontal(
            left: tabController.index == 1
                ? const Radius.circular(kRadius)
                : Radius.zero,
            right: tabController.index == 0
                ? const Radius.circular(kRadius)
                : Radius.zero,
          ),
        ),
        dividerColor: kTransparent,
        tabs: <Widget>[
          Tab(text: LocaleKeys.services.tr()),
          Tab(text: LocaleKeys.services_packages.tr()),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final Size size = MediaQuery.of(context).size;
    final AppServices appServices = GetIt.I<AppServices>();
    final Salon salon = appServices.currentSalon!;
    final bool isLtr = context.isLtr;
    const EdgeInsets cardPadding =
        EdgeInsets.symmetric(vertical: 8, horizontal: 12);
    const EdgeInsetsGeometry horizontalPadding =
        EdgeInsets.symmetric(horizontal: 12);
    final String languageCode = context.languageCode;

    final GlobalKey<State<StatefulWidget>> serviceGridKey = GlobalKey();
    final GlobalKey<State<StatefulWidget>> serviceGroupGridKey = GlobalKey();

    final ScrollController servicesGroupsController = ScrollController();
    final ScrollController servicesController = ScrollController();
    final BoxConstraints titleConstraints = BoxConstraints(
      maxWidth: size.width / 2,
    );

    return Container(
      decoration: kLinearGradientDecorationBrighter,
      child: BlocProvider<ServicesManagementCubit>(
        create: (BuildContext context) {
          final ServicesManagementCubit cubit = ServicesManagementCubit(
            appServices: appServices,
            servicesRepository: ServicesRepository(
              salonId: salon.id,
              apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
            ),
            serviceTypes: appServices.stageServices,
            availableServiceTypes: <ServiceType>[
              const ServiceType(id: 'id1', arName: 'خدمة1', enName: 'service1'),
              const ServiceType(id: 'id2', arName: 'خدمة2', enName: 'service2'),
              const ServiceType(id: 'id3', arName: 'خدمة3', enName: 'service3'),
              const ServiceType(id: 'id4', arName: 'خدمة4', enName: 'service4'),
              const ServiceType(id: 'id5', arName: 'خدمة5', enName: 'service5'),
              const ServiceType(id: 'id6', arName: 'خدمة6', enName: 'service6'),
            ],
            selectedServices: <Service>[
              Service(
                serviceTypeId: 'serviceTypeId',
                id: BigInt.from(1),
                nameEn: 'service',
                nameAr: 'خدمة',
                price: 10,
                orderCount: 1,
              ),
              Service(
                serviceTypeId: 'serviceTypeId1',
                id: BigInt.from(2),
                nameEn: 'service1',
                nameAr: 'خدمة1',
                price: 10,
                orderCount: 1,
              ),
              Service(
                serviceTypeId: 'serviceTypeId2',
                id: BigInt.from(3),
                nameEn: 'service2',
                nameAr: 'خدمة2',
                price: 10,
                orderCount: 1,
              ),
              Service(
                serviceTypeId: 'serviceTypeId3',
                id: BigInt.from(4),
                nameEn: 'service3',
                nameAr: 'خدمة3',
                price: 10,
                orderCount: 1,
              ),
              Service(
                serviceTypeId: 'serviceTypeId4',
                id: BigInt.from(5),
                nameEn: 'service4',
                nameAr: 'خدمة4',
                price: 10,
                orderCount: 1,
              ),
              Service(
                serviceTypeId: 'serviceTypeId5',
                id: BigInt.from(6),
                nameEn: 'service5',
                nameAr: 'خدمة5',
                price: 10,
                orderCount: 1,
              ),
              Service(
                serviceTypeId: 'serviceTypeId6',
                id: BigInt.from(7),
                nameEn: 'service6',
                nameAr: 'خدمة6',
                price: 10,
                orderCount: 1,
              ),
            ],
            selectedServicePackages: <ServicesPackage>[
              ServicesPackage(
                id: BigInt.from(1),
                nameEn: 'Package1',
                nameAr: 'باقة1',
                price: 25,
                orderCount: 1,
                services: <Service>[
                  Service(
                    serviceTypeId: 'serviceTypeId1',
                    id: BigInt.from(1),
                    nameEn: 'service1',
                    nameAr: 'خدمة1',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId2',
                    id: BigInt.from(2),
                    nameEn: 'service2',
                    nameAr: 'خدمة2',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId3',
                    id: BigInt.from(3),
                    nameEn: 'service3',
                    nameAr: 'خدمة3',
                    price: 10,
                    orderCount: 1,
                  ),
                ],
              ),
              ServicesPackage(
                id: BigInt.from(2),
                nameEn: 'Package2',
                nameAr: 'باقة2',
                price: 25,
                orderCount: 1,
                services: <Service>[
                  Service(
                    serviceTypeId: 'serviceTypeId4',
                    id: BigInt.from(4),
                    nameEn: 'service4',
                    nameAr: 'خدمة4',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId5',
                    id: BigInt.from(5),
                    nameEn: 'service5',
                    nameAr: 'خدمة5',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId6',
                    id: BigInt.from(6),
                    nameEn: 'service6',
                    nameAr: 'خدمة6',
                    price: 10,
                    orderCount: 1,
                  ),
                ],
              ),
              ServicesPackage(
                id: BigInt.from(3),
                nameEn: 'Package3',
                nameAr: 'باقة3',
                price: 25,
                orderCount: 1,
                services: <Service>[
                  Service(
                    serviceTypeId: 'serviceTypeId1',
                    id: BigInt.from(1),
                    nameEn: 'service1',
                    nameAr: 'خدمة1',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId2',
                    id: BigInt.from(2),
                    nameEn: 'service2',
                    nameAr: 'خدمة2',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId3',
                    id: BigInt.from(3),
                    nameEn: 'service3',
                    nameAr: 'خدمة3',
                    price: 10,
                    orderCount: 1,
                  ),
                ],
              ),
              ServicesPackage(
                id: BigInt.from(4),
                nameEn: 'Package4',
                nameAr: 'باقة4',
                price: 25,
                orderCount: 1,
                services: <Service>[
                  Service(
                    serviceTypeId: 'serviceTypeId4',
                    id: BigInt.from(4),
                    nameEn: 'service4',
                    nameAr: 'خدمة4',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId5',
                    id: BigInt.from(5),
                    nameEn: 'service5',
                    nameAr: 'خدمة5',
                    price: 10,
                    orderCount: 1,
                  ),
                  Service(
                    serviceTypeId: 'serviceTypeId6',
                    id: BigInt.from(6),
                    nameEn: 'service6',
                    nameAr: 'خدمة6',
                    price: 10,
                    orderCount: 1,
                  ),
                ],
              ),
            ],
          );

          tabController.animation!.addListener(() {
            if (tabController.animation != null &&
                (tabController.animation?.value == 1 ||
                    tabController.animation?.value == 0)) {
              cubit.onTabChanged((tabController.animation!.value).round());
            }
          });

          return cubit;
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.services_and_packages.tr()),
            bottom: PreferredSize(
              preferredSize: tabBar.preferredSize,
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
                  child: tabBar,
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
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : TabBarView(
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
                                          LocaleKeys.the_services.tr(),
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
                                  Flexible(
                                    child: ReorderableListView(
                                      key: serviceGridKey,
                                      scrollController: servicesController,
                                      physics: const BouncingScrollPhysics(),
                                      shrinkWrap: true,
                                      dragStartBehavior:
                                          DragStartBehavior.start,
                                      // padding: listPadding,
                                      buildDefaultDragHandles: false,
                                      onReorder:
                                          (int oldIndex, int newIndex) {},
                                      // proxyDecorator: proxyDecorator,
                                      children: state.selectedServices
                                          .map(
                                            (Service service) => Row(
                                              key: ValueKey<BigInt>(service.id),
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                // if (appSettings.orderOption ==
                                                // OrderOption.custom)
                                                // reorderLines(index),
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
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxLines: 2,
                                                        style: textTheme
                                                            .titleMedium,
                                                      ),
                                                    ),
                                                    subTitle1: Text(
                                                      '${service.price} ${LocaleKeys.sar.tr()}',
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor400,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ),
                                                    trailing: isUserSpecialist
                                                        ? null
                                                        : Switch(
                                                            value:
                                                                service.enabled,
                                                            onChanged:
                                                                (bool value) {
                                                              // controller
                                                              //     .toggleIsAvailable(
                                                              //         service);
                                                            },
                                                          ),
                                                    onPress: () async {
                                                      if (!isUserSpecialist) {
                                                        await CustomBottomSheet
                                                            .show(
                                                          context,
                                                          title: LocaleKeys
                                                              .edit_service
                                                              .tr(),
                                                          height: 320,
                                                          widget: Center(
                                                            child: Text(
                                                              LocaleKeys
                                                                  .edit_service
                                                                  .tr(),
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    },
                                                    leadingHeight: 80,
                                                    image: kServicePlaceholder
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
                                                LocaleKeys.services_packages
                                                    .tr(),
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
                                        Flexible(
                                          child: ReorderableListView(
                                            key: serviceGroupGridKey,
                                            scrollController:
                                                servicesGroupsController,
                                            physics:
                                                const BouncingScrollPhysics(),
                                            shrinkWrap: true,
                                            dragStartBehavior:
                                                DragStartBehavior.start,
                                            // padding: listPadding,
                                            buildDefaultDragHandles: false,
                                            // proxyDecorator: proxyDecorator,
                                            onReorder:
                                                (int oldIndex, int newIndex) {},
                                            children: state
                                                .selectedServicePackages
                                                .map(
                                                  (
                                                    ServicesPackage
                                                        servicePackage,
                                                  ) =>
                                                      Row(
                                                    key: ValueKey<BigInt>(
                                                      servicePackage.id,
                                                    ),
                                                    children: <Widget>[
                                                      // if (controller
                                                      //         .appSettings.orderOption ==
                                                      //     OrderOption.custom)
                                                      //   reorderLines(index),
                                                      Flexible(
                                                        child: CustomListTile(
                                                          selectable: false,
                                                          padding: cardPadding,
                                                          elevation: 0,
                                                          title: ConstrainedBox(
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
                                                            '${servicePackage.price} ${LocaleKeys.sar.tr()}',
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
                                                                      value: servicePackage
                                                                          .enabled,
                                                                      onChanged:
                                                                          (
                                                                        bool
                                                                            value,
                                                                      ) {
                                                                        // controller
                                                                        //     .toggleServicesGroup(
                                                                        //     serviceGroup);
                                                                      },
                                                                    ),
                                                          onPress: () {
                                                            // if (!isUserSpecialist) {
                                                            //   controller
                                                            //       .openServicesPackageSheet(
                                                            //       context,
                                                            //       servicesGroup:
                                                            //       ServicesGroup.fromMap(
                                                            //           serviceGroup
                                                            //               .toMap()));
                                                            // }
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
          ),
        ),
      ),
    );
  }
}
