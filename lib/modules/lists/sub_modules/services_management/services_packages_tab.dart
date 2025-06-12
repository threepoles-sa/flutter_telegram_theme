part of 'services_management_view.dart';

class ServicesPackagesTab extends StatelessWidget {
  final List<ServicesPackage> servicesPackages;
  final ServicesManagementState state;
  final UserPreferences userPreferences;
  final String currency;
  final bool isUserSpecialist;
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

  const ServicesPackagesTab({
    required this.servicesPackages,
    required this.state,
    required this.userPreferences,
    required this.currency,
    required this.isUserSpecialist,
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
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
                style:
                    textTheme.titleSmall?.copyWith(color: kDarkWhiteColor500),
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
                  onReorder: onReorderServicesPackages,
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
                                padding: cardPadding,
                                elevation: 0,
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
                                        valueStyle: textTheme.titleMedium?.copyWith(
                                          color: servicePackage.hasNegativeDiscount 
                                            ? Colors.orange 
                                            : kBlackColor900,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      if (servicePackage.hasNegativeDiscount) ...<Widget>[
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.warning_rounded,
                                          color: Colors.orange,
                                          size: 16,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                trailing: isUserSpecialist
                                    ? null
                                    : Switch(
                                        value: servicePackage.isActive,
                                        onChanged: (bool value) =>
                                            onPackageStatusChanged(
                                          servicePackage,
                                        ),
                                      ),
                                onPress: () {
                                  if (!isUserSpecialist) {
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
