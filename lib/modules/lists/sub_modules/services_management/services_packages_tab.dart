part of 'services_management_view.dart';

class ServicesPackagesTab extends StatelessWidget {
  final List<ServicesPackage> servicesPackages;
  final ServicesManagementState state;
  final UserPreferences userPreferences;
  final String currency;
  final BoxConstraints titleConstraints;
  final EdgeInsets cardPadding;
  final ScrollController servicesGroupsController;
  final GlobalKey serviceGroupGridKey;
  final Function(ServicesPackage) onPackageUpdated;
  final Function(ServicesPackage) onPackageStatusChanged;
  final Function(int, int) onReorderServicesPackages;
  final Widget Function(int) reorderLines;
  final Widget Function(Widget, int, Animation<double>) proxyDecorator;
  final Widget loadingWidget;
  final StackRouter appRouter;
  final Function()? onServicesChanged;
  final EventSender? eventSender;
  final ShareekEventTags eventTags;

  const ServicesPackagesTab({
    required this.servicesPackages,
    required this.state,
    required this.userPreferences,
    required this.currency,
    required this.titleConstraints,
    required this.cardPadding,
    required this.servicesGroupsController,
    required this.serviceGroupGridKey,
    required this.onPackageUpdated,
    required this.onPackageStatusChanged,
    required this.onReorderServicesPackages,
    required this.reorderLines,
    required this.proxyDecorator,
    required this.loadingWidget,
    required this.appRouter,
    required this.onServicesChanged,
    required this.eventSender,
    required this.eventTags,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppColors appColors = context.appColors;
    final bool hasPackagesWithNegativeDiscount = servicesPackages.any(
      (ServicesPackage package) => package.hasNegativeDiscount,
    );

    return Column(
      children: <Widget>[
        // Services packages list title
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                LocaleKeys.services_packages.tr(),
                style: textTheme.titleMedium,
              ),
              Text(
                '(${servicesPackages.length})',
                style: textTheme.titleSmall?.copyWith(
                  color: appColors.onSurfaceHint,
                ),
              ),
            ],
          ),
        ),
        // Pricing warning info message
        if (hasPackagesWithNegativeDiscount)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: appColors.warningContainer,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: appColors.warningBorder, width: 1),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.info_outline, color: appColors.warning, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    LocaleKeys.packages_negative_discount_warning.tr(),
                    style: textTheme.bodySmall?.copyWith(
                      color: appColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
        // Services packages list
        Flexible(
          child: state.moduleStatus.isLoading
              ? loadingWidget
              : ReorderableListView(
                  key: serviceGroupGridKey,
                  padding: const EdgeInsets.only(bottom: 120),
                  scrollController: servicesGroupsController,
                  physics: const BouncingScrollPhysics(),
                  shrinkWrap: true,
                  dragStartBehavior: DragStartBehavior.start,
                  buildDefaultDragHandles: false,
                  proxyDecorator: proxyDecorator,
                  onReorder: (int oldIndex, int newIndex) {
                    eventSender?.addEvent(
                      AnalyticsEvent(
                        eventTags.itemClicked,
                        properties: <String, dynamic>{
                          'item_name': 'service_package_reorder',
                          'action': 'reorder',
                          'old_index': oldIndex,
                          'new_index': newIndex,
                        },
                      ),
                    );
                    onReorderServicesPackages(oldIndex, newIndex);
                  },
                  children: servicesPackages
                      .map(
                        (ServicesPackage servicePackage) => Row(
                          key: ValueKey<String>(servicePackage.id),
                          children: <Widget>[
                            if (userPreferences.servicesOrderOption ==
                                ServicesOrderOption.custom)
                              reorderLines(
                                servicesPackages.indexOf(servicePackage),
                              ),
                            Flexible(
                              child: CustomListTile(
                                selectable: false,
                                margin: cardPadding,
                                elevation: 0,
                                borderColor: servicePackage.hasNegativeDiscount
                                    ? appColors.warning
                                    : appColors.cardBorderSubtle,
                                title: ConstrainedBox(
                                  constraints: titleConstraints,
                                  child: Text(
                                    servicePackage.name,
                                    textAlign: TextAlign.start,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                    style: textTheme.titleMedium,
                                  ),
                                ),
                                subTitle1: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      MoneyText(
                                        currency: currency,
                                        value: servicePackage.price,
                                        valueStyle: textTheme.titleMedium
                                            ?.copyWith(
                                              color:
                                                  servicePackage
                                                      .hasNegativeDiscount
                                                  ? appColors.warning
                                                  : appColors
                                                        .onSurfaceSecondary,
                                              fontWeight: FontWeight.w400,
                                            ),
                                      ),
                                      if (servicePackage
                                          .hasNegativeDiscount) ...<Widget>[
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.warning_rounded,
                                          color: appColors.warning,
                                          size: 16,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                trailing:
                                    PermissionHelper.hasPermission(
                                      PermissionKey.editService,
                                    )
                                    ? BlocBuilder<
                                        ServicesManagementCubit,
                                        ServicesManagementState
                                      >(
                                        buildWhen: (_, ServicesManagementState next) =>
                                            next.packageRequestStatus[servicePackage
                                                .id] !=
                                            state
                                                .packageRequestStatus[servicePackage
                                                .id],
                                        builder:
                                            (
                                              BuildContext context,
                                              ServicesManagementState state,
                                            ) => AnimatedSwitch(
                                              value: servicePackage.isActive,
                                              loading:
                                                  state
                                                      .packageRequestStatus[servicePackage
                                                          .id]
                                                      ?.isLoading ??
                                                  false,
                                              activeColor: kPrimaryColor,
                                              inactiveColor: appColors.outline,
                                              onChanged: (bool value) {
                                                eventSender?.addEvent(
                                                  AnalyticsEvent(
                                                    eventTags.itemClicked,
                                                    properties: <String, dynamic>{
                                                      'item_name':
                                                          'service_package_status',
                                                      'action': value
                                                          ? 'activate'
                                                          : 'deactivate',
                                                      'package_id':
                                                          servicePackage.id,
                                                    },
                                                  ),
                                                );
                                                onPackageStatusChanged(
                                                  servicePackage,
                                                );
                                              },
                                            ),
                                      )
                                    : null,
                                onPress: () {
                                  if (PermissionHelper.hasPermission(
                                    PermissionKey.editService,
                                  )) {
                                    eventSender?.addEvent(
                                      AnalyticsEvent(
                                        eventTags.itemClicked,
                                        properties: <String, dynamic>{
                                          'item_name': 'edit_service_package',
                                          'action': 'open',
                                          'package_id': servicePackage.id,
                                        },
                                      ),
                                    );
                                    appRouter.push(
                                      ServicesPackageEditingRoute(
                                        availableServices:
                                            state.selectedServices,
                                        servicesPackage: servicePackage,
                                        onPackageUpdated:
                                            (ServicesPackage? value) {
                                              if (value != null) {
                                                onPackageUpdated(value);
                                              }
                                            },
                                      ),
                                    );
                                  }
                                },
                                leadingHeight: 80,
                                image: servicePackage.imgUrl.isNotBlank
                                    ? CachedNetworkImageProvider(
                                        servicePackage.imgUrl!,
                                      )
                                    : kServicePlaceholder.image,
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
  }
}
