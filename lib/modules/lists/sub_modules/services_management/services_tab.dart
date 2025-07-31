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
  final EventSender? eventSender;
  final ShareekEventTags? eventTags;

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
    required this.eventSender,
    required this.eventTags,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        // Services list title
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                LocaleKeys.services.tr(),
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
                  ? _buildEmptyServicesWidget(context, textTheme)
                  : _buildServicesListWithPlaceholders(context, textTheme),
        ),
      ],
    );
  }

  /// Builds the widget to show when there are no services
  /// Shows placeholder services for new users or empty message for existing users
  Widget _buildEmptyServicesWidget(BuildContext context, TextTheme textTheme) {
    final AppServices appServices = GetIt.I<AppServices>();
    final bool isNewUser = true;

    if (isNewUser && !isUserSpecialist) {
      return _buildPlaceholderServices(context, textTheme);
    } else {
      return Padding(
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
      );
    }
  }

  /// Builds services list with placeholders for new users
  Widget _buildServicesListWithPlaceholders(
      BuildContext context, TextTheme textTheme) {
    final AppServices appServices = GetIt.I<AppServices>();
    final bool isNewUser = true;

    // If not a new user or is a specialist, show normal services list
    if (!isNewUser || isUserSpecialist) {
      return _buildNormalServicesList();
    }

    // For new users, show services mixed with placeholders
    return _buildMixedServicesList(context, textTheme);
  }

  /// Builds the normal reorderable services list
  Widget _buildNormalServicesList() {
    return ReorderableListView(
      key: serviceGridKey,
      scrollController: servicesController,
      padding: const EdgeInsets.only(bottom: 120),
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      dragStartBehavior: DragStartBehavior.start,
      buildDefaultDragHandles: false,
      onReorder: (int oldIndex, int newIndex) {
        eventSender?.addEvent(
          AnalyticsEvent(
            eventTags?.itemClicked ?? 'item_clicked',
            properties: <String, dynamic>{
              'item_name': 'service_reorder',
              'action': 'reorder',
              'old_index': oldIndex,
              'new_index': newIndex,
            },
          ),
        );
        onReorderServices(oldIndex, newIndex);
      },
      proxyDecorator: proxyDecorator,
      children: services
          .map(
            (Service service) => Builder(
              key: ValueKey('service_${service.id}'),
              builder: (BuildContext context) => Row(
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
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      subTitle1: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: MoneyText(
                          currency: currency,
                          value: service.price,
                          valueStyle:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: kBlackColor900,
                                    fontWeight: FontWeight.w400,
                                  ),
                        ),
                      ),
                      trailing: isUserSpecialist
                          ? null
                          : Switch(
                              value: service.isActive,
                              onChanged: (bool value) {
                                eventSender?.addEvent(
                                  AnalyticsEvent(
                                    eventTags?.itemClicked ?? 'item_clicked',
                                    properties: <String, dynamic>{
                                      'item_name': 'service_status',
                                      'action':
                                          value ? 'activate' : 'deactivate',
                                      'service_id': service.id,
                                    },
                                  ),
                                );
                                onServiceStatusChanged(service);
                              },
                            ),
                      onPress: () async {
                        if (!isUserSpecialist) {
                          eventSender?.addEvent(
                            AnalyticsEvent(
                              eventTags?.itemClicked ?? 'item_clicked',
                              properties: <String, dynamic>{
                                'item_name': 'edit_service',
                                'action': 'open',
                                'service_id': service.id,
                              },
                            ),
                          );
                          await appRouter.push(
                            ServiceEditingRoute(
                              service: service,
                              onServiceUpdated: (Service? updatedService) {
                                if (updatedService != null) {
                                  onServiceUpdated(updatedService);
                                }
                              },
                            ),
                          );
                        }
                      },
                      leadingHeight: 80,
                      image: service.imgUrl.isNotBlank
                          ? CachedNetworkImageProvider(service.imgUrl!)
                          : kServicePlaceholder.image,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  /// Builds mixed list of actual services and placeholder services
  Widget _buildMixedServicesList(BuildContext context, TextTheme textTheme) {
    final List<String> commonServices = [
      'hair_cutting',
      'beard_shaving',
      'hair_dry',
      'face_mask',
      'full_beard_dye',
      'mustache_dye',
      'cheeks_wax',
      'hair_cutting_with_machine',
    ];

    // Filter out services that already exist in the salon
    final List<String> availableServices = commonServices.where((serviceKey) {
      final serviceName = _getServiceName(serviceKey);
      return !services.any(
          (service) => service.name.toLowerCase() == serviceName.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        // Existing services first
        if (services.isNotEmpty) ...[
          Padding(
            key: const ValueKey('services_header'),
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Text(
              LocaleKeys.your_services.tr(),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...services.map((service) => Padding(
                key: ValueKey('service_${service.id}'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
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
                    alignment: AlignmentDirectional.centerStart,
                    child: MoneyText(
                      currency: currency,
                      value: service.price,
                      valueStyle: textTheme.titleMedium?.copyWith(
                        color: kBlackColor900,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  trailing: isUserSpecialist
                      ? null
                      : Switch(
                          value: service.isActive,
                          onChanged: (bool value) {
                            eventSender?.addEvent(
                              AnalyticsEvent(
                                eventTags?.itemClicked ?? 'item_clicked',
                                properties: <String, dynamic>{
                                  'item_name': 'service_status',
                                  'action': value ? 'activate' : 'deactivate',
                                  'service_id': service.id,
                                },
                              ),
                            );
                            onServiceStatusChanged(service);
                          },
                        ),
                  onPress: () async {
                    if (!isUserSpecialist) {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTags?.itemClicked ?? 'item_clicked',
                          properties: <String, dynamic>{
                            'item_name': 'edit_service',
                            'action': 'open',
                            'service_id': service.id,
                          },
                        ),
                      );
                      await appRouter.push(
                        ServiceEditingRoute(
                          service: service,
                          onServiceUpdated: (Service? updatedService) {
                            if (updatedService != null) {
                              onServiceUpdated(updatedService);
                            }
                          },
                        ),
                      );
                    }
                  },
                  leadingHeight: 80,
                  image: service.imgUrl.isNotBlank
                      ? CachedNetworkImageProvider(service.imgUrl!)
                      : kServicePlaceholder.image,
                ),
              )),
        ],

        // Show placeholder services if available
        if (availableServices.isNotEmpty) ...[
          // Header section with icon and text
          Padding(
            key: const ValueKey('placeholder_header'),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Container(
              padding: const EdgeInsets.all(16.0),
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              decoration: BoxDecoration(
                color: kPrimaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: kPrimaryColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: const BoxDecoration(
                      color: kPrimaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: kWhiteColor100,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LocaleKeys.add_more_services.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: kPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          LocaleKeys.tap_to_add_common_services.tr(),
                          style: textTheme.bodySmall?.copyWith(
                            color: kPrimaryColor.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Available placeholder services
          ...availableServices.map((serviceKey) {
            final serviceName = _getServiceName(serviceKey);
            return Padding(
              key: ValueKey('placeholder_$serviceKey'),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: CustomListTile(
                selectable: false,
                padding: cardPadding,
                title: Text(
                  serviceName,
                  style: textTheme.titleMedium,
                ),
                subTitle1: Text(
                  LocaleKeys.tap_to_set_price.tr(),
                  style: textTheme.bodyMedium?.copyWith(
                    color: kGrayColor500,
                  ),
                ),
                trailing: const Icon(
                  Icons.add_circle_outline,
                  color: kPrimaryColor,
                ),
                onPress: () =>
                    _showPriceSelectionSheet(context, serviceKey, serviceName),
                leadingHeight: 80,
                image: kServicePlaceholder.image,
              ),
            );
          }),
        ],
      ],
    );
  }

  /// Builds placeholder services for new users
  Widget _buildPlaceholderServices(BuildContext context, TextTheme textTheme) {
    final List<String> commonServices = [
      'hair_cutting',
      'beard_shaving',
      'hair_dry',
      'face_mask',
      'full_beard_dye',
      'mustache_dye',
      'cheeks_wax',
      'hair_cutting_with_machine',
    ];

    // Filter out services that already exist in the salon
    final List<String> availableServices = commonServices.where((serviceKey) {
      final serviceName = _getServiceName(serviceKey);
      return !services.any(
          (service) => service.name.toLowerCase() == serviceName.toLowerCase());
    }).toList();

    // If no placeholder services available, show empty message
    if (availableServices.isEmpty) {
      return Padding(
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
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header section with icon and text
          Container(
            padding: const EdgeInsets.all(16.0),
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            decoration: BoxDecoration(
              color: kPrimaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: kPrimaryColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: const BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: kWhiteColor100,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Common Services',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: kPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to add a service to your salon',
                        style: textTheme.bodySmall?.copyWith(
                          color: kPrimaryColor.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 120),
              itemCount: availableServices.length,
              itemBuilder: (context, index) {
                final serviceKey = availableServices[index];
                final serviceName = _getServiceName(serviceKey);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: CustomListTile(
                    selectable: false,
                    padding: cardPadding,
                    title: Text(
                      serviceName,
                      style: textTheme.titleMedium,
                    ),
                    subTitle1: Text(
                      'Tap to set price',
                      style: textTheme.bodyMedium?.copyWith(
                        color: kGrayColor500,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.add_circle_outline,
                      color: kPrimaryColor,
                    ),
                    onPress: () => _showPriceSelectionSheet(
                        context, serviceKey, serviceName),
                    leadingHeight: 80,
                    image: kServicePlaceholder.image,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Gets the translated service name from the service key
  String _getServiceName(String serviceKey) {
    // Use the translation key directly if available
    try {
      // First try to translate using the service key
      final translated = serviceKey.tr();
      // If translation returns the same key, it means no translation was found
      if (translated != serviceKey) {
        return translated;
      }
    } catch (e) {
      // Translation failed, continue to fallback
    }

    // Fallback to formatted service name if translation is not available
    return serviceKey
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) =>
            word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  /// Shows a bottom sheet to set the price for a selected service
  void _showPriceSelectionSheet(
      BuildContext context, String serviceKey, String serviceName) {
    final TextEditingController priceController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: kWhiteColor100,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LocaleKeys.add_new_service.tr(),
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  serviceName,
                  style: context.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                BorderlessTextField(
                  controller: priceController,
                  labelWidget: Text(
                    LocaleKeys.price.tr(),
                    style: context.textTheme.bodyLarge,
                  ),
                  textInputAction: TextInputAction.done,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    PriceInputFormatter(),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return LocaleKeys.please_enter_the_service_price.tr();
                    }
                    final price = double.tryParse(value);
                    if (price == null || price <= 0) {
                      return LocaleKeys.please_enter_the_service_price.tr();
                    }
                    return null;
                  },
                  autofocus: true,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(LocaleKeys.cancel.tr()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _createServiceFromPlaceholder(
                          context,
                          formKey,
                          serviceName,
                          priceController.text,
                        ),
                        child: Text(LocaleKeys.add.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Creates a service from the selected placeholder
  void _createServiceFromPlaceholder(
    BuildContext context,
    GlobalKey<FormState> formKey,
    String serviceName,
    String priceText,
  ) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final double price = double.parse(priceText);

    Navigator.of(context).pop();

    // Navigate to service editing to create the service
    await appRouter.push(
      ServiceEditingRoute(
        onServiceCreated: (Service service) {
          eventSender?.addEvent(
            AnalyticsEvent(
              eventTags?.itemClicked ?? 'item_clicked',
              properties: <String, dynamic>{
                'item_name': 'placeholder_service_created',
                'service_name': serviceName,
                'price': price,
              },
            ),
          );
          onServiceUpdated(service);
          onServicesChanged?.call();
        },
        service: Service(
          id: '',
          name: serviceName,
          price: price,
          orderCount: 0,
          isActive: true,
        ),
      ),
    );
  }
}
