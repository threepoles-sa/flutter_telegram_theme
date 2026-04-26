part of 'services_management_view.dart';

class ServicesTab extends StatelessWidget {
  final List<Service> services;
  final ServicesManagementState state;
  final UserPreferences userPreferences;
  final String currency;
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
    final AppColors appColors = context.appColors;
    return Column(
      children: <Widget>[
        // Services list title
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(LocaleKeys.services.tr(), style: textTheme.titleMedium),
              Text(
                '(${services.length})',
                style: textTheme.titleSmall?.copyWith(
                  color: appColors.onSurfaceHint,
                ),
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
    final bool isNewSalon = context
        .read<ServicesManagementCubit>()
        .state
        .isNewSalon;
    final AppColors appColors = context.appColors;

    if (isNewSalon &&
        PermissionHelper.hasPermission(PermissionKey.createService)) {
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
                color: appColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
  }

  /// Builds services list with placeholders for new salons
  Widget _buildServicesListWithPlaceholders(
    BuildContext context,
    TextTheme textTheme,
  ) {
    final bool isNewSalon = context
        .read<ServicesManagementCubit>()
        .state
        .isNewSalon;

    // If not a new salon or is a specialist, show normal services list
    if (!isNewSalon ||
        !PermissionHelper.hasPermission(PermissionKey.createService)) {
      return _buildNormalServicesList(context, textTheme);
    }

    // For new salons, show services mixed with placeholders
    return _buildMixedServicesList(context, textTheme);
  }

  /// Builds the normal reorderable services list
  Widget _buildNormalServicesList(BuildContext context, TextTheme textTheme) {
    final AppColors appColors = context.appColors;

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
                      margin: cardPadding,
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
                          valueStyle: textTheme.titleMedium?.copyWith(
                            color: appColors.onSurfaceSecondary,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      subTitle2: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '4.8',
                            style: textTheme.bodyMedium?.copyWith(
                              color: appColors.onSurfaceSecondary,
                            ),
                          ),
                        ],
                      ),
                      trailing:
                          PermissionHelper.hasPermission(
                            PermissionKey.editService,
                          )
                          ? BlocBuilder<
                              ServicesManagementCubit,
                              ServicesManagementState
                            >(
                              buildWhen:
                                  (
                                    ServicesManagementState previous,
                                    ServicesManagementState current,
                                  ) =>
                                      previous.serviceRequestStatus[service
                                          .id] !=
                                      current.serviceRequestStatus[service.id],
                              builder:
                                  (
                                    BuildContext context,
                                    ServicesManagementState state,
                                  ) => AnimatedSwitch(
                                    value: service.isActive,
                                    loading:
                                        state
                                            .serviceRequestStatus[service.id]
                                            ?.isLoading ??
                                        false,
                                    activeColor: kPrimaryColor,
                                    inactiveColor: context.appColors.outline,
                                    onChanged: (bool value) {
                                      eventSender?.addEvent(
                                        AnalyticsEvent(
                                          eventTags?.itemClicked ??
                                              'item_clicked',
                                          properties: <String, dynamic>{
                                            'item_name': 'service_status',
                                            'action': value
                                                ? 'activate'
                                                : 'deactivate',
                                            'service_id': service.id,
                                          },
                                        ),
                                      );
                                      onServiceStatusChanged(service);
                                    },
                                  ),
                            )
                          : null,
                      onPress: () async {
                        if (PermissionHelper.hasPermission(
                          PermissionKey.editService,
                        )) {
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
    // Use commonServices from state instead of hardcoded list
    final List<String> commonServices = state.commonServices;
    final AppColors appColors = context.appColors;

    // Filter out services that already exist in the salon
    final List<String> availableServices = commonServices.where((
      String serviceKey,
    ) {
      final String serviceName = _getServiceName(serviceKey);
      return !services.any(
        (Service service) =>
            service.name.toLowerCase() == serviceName.toLowerCase(),
      );
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: <Widget>[
        // Existing services first
        if (services.isNotEmpty) ...<Widget>[
          Padding(
            key: const ValueKey('services_header'),
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 8.0,
            ),
            child: Text(
              LocaleKeys.your_services.tr(),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...services.map(
            (Service service) => CustomListTile(
              key: ValueKey('service_${service.id}'),
              selectable: false,
              margin: cardPadding,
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
                    color: appColors.onSurfaceSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              subTitle2: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '4.8',
                    style: textTheme.bodyMedium?.copyWith(
                      color: appColors.onSurfaceSecondary,
                    ),
                  ),
                ],
              ),
              trailing:
                  PermissionHelper.hasPermission(PermissionKey.editService)
                  ? AnimatedSwitch(
                      value: service.isActive,
                      loading:
                          state.serviceRequestStatus[service.id]?.isLoading ??
                          false,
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
                    )
                  : null,
              onPress: () async {
                if (PermissionHelper.hasPermission(PermissionKey.editService)) {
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

        // Show placeholder services if available
        if (availableServices.isNotEmpty) ...<Widget>[
          // Header section with icon and text
          Padding(
            key: const ValueKey('placeholder_header'),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.all(12.0),
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              decoration: BoxDecoration(
                color: appColors.primaryContainerSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: appColors.primaryOutline, width: 1),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: appColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: appColors.onPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          LocaleKeys.add_more_services.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: appColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          LocaleKeys.tap_to_add_common_services.tr(),
                          style: textTheme.bodySmall?.copyWith(
                            color: appColors.primaryOutlineMedium,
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
          ...availableServices.map((String serviceKey) {
            final String serviceName = _getServiceName(serviceKey);
            return CustomListTile(
              key: ValueKey('placeholder_$serviceKey'),
              selectable: false,
              margin: cardPadding,
              title: Text(serviceName, style: textTheme.titleMedium),
              subTitle1: Text(
                LocaleKeys.tap_to_set_price.tr(),
                style: textTheme.bodyMedium?.copyWith(
                  color: appColors.onSurfaceVariant,
                ),
              ),
              trailing: Icon(
                Icons.add_circle_outline,
                color: appColors.primary,
              ),
              onPress: () =>
                  _showPriceSelectionSheet(context, serviceKey, serviceName),
              leadingHeight: 80,
              image: kServicePlaceholder.image,
            );
          }),
        ],
      ],
    );
  }

  /// Builds placeholder services for new users
  Widget _buildPlaceholderServices(BuildContext context, TextTheme textTheme) {
    // Use commonServices from state instead of hardcoded list
    final List<String> commonServices = state.commonServices;
    final AppColors appColors = context.appColors;

    // Filter out services that already exist in the salon
    final List<String> availableServices = commonServices.where((
      String serviceKey,
    ) {
      final String serviceName = _getServiceName(serviceKey);
      return !services.any(
        (Service service) =>
            service.name.toLowerCase() == serviceName.toLowerCase(),
      );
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
                color: appColors.onSurfaceVariant,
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
              color: appColors.primaryContainerSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: appColors.primaryOutline, width: 1),
            ),
            child: Row(
              spacing: 12,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: appColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    color: appColors.onPrimary,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: Column(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        LocaleKeys.common_services.tr(),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: appColors.primary,
                        ),
                      ),
                      Text(
                        LocaleKeys.tap_to_add_common_services.tr(),
                        style: textTheme.bodySmall?.copyWith(
                          color: appColors.primaryOutlineMedium,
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
              itemBuilder: (BuildContext context, int index) {
                final String serviceKey = availableServices[index];
                final String serviceName = _getServiceName(serviceKey);
                final AppColors colors = context.appColors;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: CustomListTile(
                    selectable: false,
                    margin: cardPadding,
                    title: Text(serviceName, style: textTheme.titleMedium),
                    subTitle1: Text(
                      LocaleKeys.tap_to_set_price.tr(),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    trailing: Icon(
                      Icons.add_circle_outline,
                      color: colors.primary,
                    ),
                    onPress: () => _showPriceSelectionSheet(
                      context,
                      serviceKey,
                      serviceName,
                    ),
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
      final String translated = serviceKey.tr();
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
        .map(
          (String word) =>
              word.isEmpty ? word : word[0].toUpperCase() + word.substring(1),
        )
        .join(' ');
  }

  /// Shows a bottom sheet to set the price for a selected service
  void _showPriceSelectionSheet(
    BuildContext context,
    String serviceKey,
    String serviceName,
  ) {
    final TextEditingController priceController = TextEditingController();
    final TextEditingController durationController = TextEditingController(
      text: DateTimeHelper.formatDuration(
        duration: const Duration(minutes: 30),
      ),
    );
    final TextEditingController descriptionController = TextEditingController();
    Duration selectedDuration = const Duration(minutes: 30);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    CustomBottomSheet.show(
      context,
      enableDrag: false,
      // useRootNavigator: true,
      height: 680,
      title: LocaleKeys.add_new_service.tr(),
      widget: (BuildContext context) {
        final TextTheme textTheme = Theme.of(context).textTheme;
        return BlocProvider<ServicesManagementCubit>.value(
          value: GetIt.I<ServicesManagementCubit>(),
          child: Form(
            key: formKey,
            child: Column(
              spacing: 24,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                kGap0,

                Builder(
                  builder: (BuildContext context) {
                    final AppColors appColors = context.appColors;
                    return Container(
                      decoration: BoxDecoration(
                        color: appColors.primary,
                        borderRadius: kDefaultRadius,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        serviceName,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: appColors.onPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),

                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    shrinkWrap: true,
                    children: <Widget>[
                      // Price
                      BorderlessTextField(
                        controller: priceController,
                        labelWidget: Text.rich(
                          TextSpan(
                            text: LocaleKeys.service_price.tr(),
                            children: <TextSpan>[
                              TextSpan(
                                text: ' *',
                                style: textTheme.titleMedium?.copyWith(
                                  color: kRedColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        textInputAction: TextInputAction.done,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: <TextInputFormatter>[
                          PriceInputFormatter(),
                        ],
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return LocaleKeys.please_enter_the_service_price
                                .tr();
                          }
                          final double? price = double.tryParse(value);
                          if (price == null || price <= 0) {
                            return LocaleKeys.please_enter_the_service_price
                                .tr();
                          }
                          return null;
                        },
                        autofocus: true,
                      ),

                      // Duration
                      BorderlessTextField(
                        controller: durationController,
                        readOnly: true,
                        labelWidget: Text(
                          LocaleKeys.service_duration.tr(),
                          style: context.textTheme.bodyLarge,
                        ),
                        suffixWidget: const Icon(Icons.access_time_outlined),
                        onTap: () async {
                          final Duration? pickedDuration =
                              await DateTimeHelper.durationDialogPicker(
                                context: context,
                                title: LocaleKeys.service_duration.tr(),
                                initialDuration: selectedDuration,
                              );
                          if (pickedDuration == null) {
                            return;
                          }
                          selectedDuration = pickedDuration;
                          durationController.text =
                              DateTimeHelper.formatDuration(
                                duration: pickedDuration,
                              );
                        },
                      ),

                      // Description
                      BorderlessTextField(
                        controller: descriptionController,
                        textInputAction: TextInputAction.newline,
                        keyboardType: TextInputType.multiline,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: 255,
                        inputFormatters: <TextInputFormatter>[
                          MaxLengthFormatter(255),
                        ],
                        labelWidget: Text(
                          LocaleKeys.service_description.tr(),
                          style: context.textTheme.bodyLarge,
                        ),
                        validator: (String? value) {
                          if (value != null && value.trim().length > 255) {
                            return LocaleKeys.description_max_length.tr();
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      spacing: 16,
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(LocaleKeys.cancel.tr()),
                          ),
                        ),
                        Expanded(
                          child:
                              BlocBuilder<
                                ServicesManagementCubit,
                                ServicesManagementState
                              >(
                                bloc: GetIt.I<ServicesManagementCubit>(),
                                buildWhen:
                                    (
                                      ServicesManagementState previous,
                                      ServicesManagementState current,
                                    ) =>
                                        previous.commonServices !=
                                            current.commonServices ||
                                        previous.requestStatus !=
                                            current.requestStatus,
                                builder:
                                    (
                                      BuildContext context,
                                      ServicesManagementState state,
                                    ) => IndicatorButton(
                                      isLoading: state.requestStatus.isLoading,
                                      onPressed: () =>
                                          state.requestStatus.isLoading
                                          ? null
                                          : _createServiceFromPlaceholder(
                                              context,
                                              context
                                                  .read<
                                                    ServicesManagementCubit
                                                  >(),
                                              formKey,
                                              serviceKey,
                                              serviceName,
                                              priceController.text,
                                              duration: selectedDuration,
                                              description:
                                                  descriptionController.text
                                                      .trim()
                                                      .isEmpty
                                                  ? null
                                                  : descriptionController.text
                                                        .trim(),
                                            ),
                                      text: LocaleKeys.add.tr(),
                                      onLoadingText: LocaleKeys.creating_service
                                          .tr(),
                                    ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Creates a service from the selected placeholder
  Future<void> _createServiceFromPlaceholder(
    BuildContext context,
    ServicesManagementCubit cubit,
    GlobalKey<FormState> formKey,
    String serviceKey,
    String serviceName,
    String priceText, {
    Duration? duration,
    String? description,
  }) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    await cubit
        .createService(
          Service(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: serviceName,
            price: double.tryParse(priceText) ?? 0,
            duration: duration ?? const Duration(minutes: 30),
            description: description,
            orderCount: 0,
            isActive: true,
          ),
          serviceKey: serviceKey,
        )
        .then(
          (Either<String, Service> value) => value.fold(
            (String errorMessage) =>
                context.showErrorSnackBar(message: errorMessage),
            (Service newService) async {
              final AppServices? appServices = GetIt.I.getSafe<AppServices>();

              if (appServices != null &&
                  appServices.isAbleToCompleteSetupProcess &&
                  !(appServices.salon?.hasServices ?? false)) {
                appServices
                  ..updateSalon(
                    appServices.salon!.copyWith(
                      services: <String>[
                        ...appServices.salon?.services ?? <String>[],
                        newService.id,
                      ],
                    ),
                  )
                  ..updateSetupProgress(isServicesCompleted: true);
              }

              onServiceUpdated(newService);
              onServicesChanged?.call();
              Navigator.of(context).pop();

              context.showSuccessSnackBar(
                message: LocaleKeys.service_created_successfully.tr(),
              );
            },
          ),
        );
  }
}
