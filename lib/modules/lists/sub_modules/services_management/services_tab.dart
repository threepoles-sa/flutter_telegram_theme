part of 'services_management_view.dart';

class ServicesTab extends StatelessWidget {
  final List<Service> services;
  final ServicesManagementState state;
  final UserPreferences userPreferences;
  final String currency;
  final bool isUserSpecialist;
  final BoxConstraints titleConstraints;
  final EdgeInsets cardPadding;
  final ScrollController servicesController;
  final GlobalKey serviceGridKey;
  final Function(Service) onServiceUpdated;
  final Function(Service) onServiceStatusChanged;
  final Function(int, int) onReorderServices;
  final Widget Function(int) reorderLines;
  final Widget Function(Widget, int, Animation<double>) proxyDecorator;
  final Widget loadingWidget;
  final StackRouter appRouter;
  final Function()? onServicesChanged;

  const ServicesTab({
    required this.services,
    required this.state,
    required this.userPreferences,
    required this.currency,
    required this.isUserSpecialist,
    required this.titleConstraints,
    required this.cardPadding,
    required this.servicesController,
    required this.serviceGridKey,
    required this.onServiceUpdated,
    required this.onServiceStatusChanged,
    required this.onReorderServices,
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
        // Services list title
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                LocaleKeys.the_services.tr().capitalizeFirst,
                style: textTheme.titleMedium,
              ),
              Text(
                '(${services.length})',
                style:
                    textTheme.titleSmall?.copyWith(color: kDarkWhiteColor500),
              ),
            ],
          ),
        ),
        // Services list
        Flexible(
          child: state.moduleStatus.isLoading
              ? loadingWidget
              : services.isEmpty && !state.moduleStatus.isLoading
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            LocaleKeys.empty_service_message.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: kGrayColor500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ReorderableListView(
                      key: serviceGridKey,
                      scrollController: servicesController,
                      padding: const EdgeInsets.only(bottom: 120),
                      physics: const BouncingScrollPhysics(),
                      shrinkWrap: true,
                      dragStartBehavior: DragStartBehavior.start,
                      buildDefaultDragHandles: false,
                      onReorder: onReorderServices,
                      proxyDecorator: proxyDecorator,
                      children: services
                          .map(
                            (Service service) => Row(
                              key: ValueKey<String>(service.id),
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (userPreferences.servicesOrderOption ==
                                    ServicesOrderOption.custom)
                                  reorderLines(services.indexOf(service)),
                                Flexible(
                                  child: CustomListTile(
                                    selectable: false,
                                    padding: cardPadding,
                                    title: ConstrainedBox(
                                      constraints: titleConstraints,
                                      child: Text(
                                        service.name,
                                        textAlign: TextAlign.start,
                                        softWrap: true,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                        style: textTheme.titleMedium,
                                      ),
                                    ),
                                    subTitle1: Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: MoneyText(
                                        currency: currency,
                                        value: service.price,
                                        valueStyle:
                                            textTheme.titleMedium?.copyWith(
                                          color: kBlackColor900,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    trailing: isUserSpecialist
                                        ? null
                                        : Switch(
                                            value: service.isActive,
                                            onChanged: (bool value) =>
                                                onServiceStatusChanged(service),
                                          ),
                                    onPress: () async {
                                      if (!isUserSpecialist) {
                                        await appRouter.push(
                                          ServiceEditingRoute(
                                            service: service,
                                            onServiceUpdated:
                                                (Service? updatedService) {
                                              if (updatedService != null) {
                                                onServiceUpdated(
                                                    updatedService);
                                              }
                                            },
                                          ),
                                        );
                                      }
                                    },
                                    leadingHeight: 80,
                                    image: service.imgUrl.isNotBlank
                                        ? CachedNetworkImageProvider(
                                            service.imgUrl!)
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
