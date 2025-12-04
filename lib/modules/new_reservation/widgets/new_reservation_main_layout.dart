part of '../new_reservation_view.dart';

class NewReservationMainLayout extends StatelessWidget {
  final bool isTablet;
  final NewReservationState state;
  final User user;
  final String currency;
  final SalonSettings salonSettings;
  final EdgeInsetsGeometry widgetPadding;
  final Size size;
  final TextEditingController dateFieldController;
  final TextEditingController clientNameController;
  final TextEditingController clientPhoneController;
  final FocusNode clientPhoneFocusNode;
  final GlobalKey<FormState> clientFormKey;
  final bool isEdit;
  final String dateFormat;
  final Future<void> Function({
    required BuildContext context,
    required NewReservationState state,
    required String currency,
  })
  pickServices;
  final Future<void> Function(BuildContext, SalonSettings, {bool isRetrying})
  onConfirmReservation;
  final bool Function(BuildContext) isFunctionActionAccessible;
  final ItemScrollController? itemScrollController;
  final ScrollOffsetController? scrollOffsetController;
  final ItemPositionsListener? itemPositionsListener;
  final GlobalKey? servicesKey;
  final GlobalKey? specialistKey;
  final GlobalKey? clientKey;

  const NewReservationMainLayout({
    required this.isTablet,
    required this.state,
    required this.user,
    required this.currency,
    required this.salonSettings,
    required this.widgetPadding,
    required this.size,
    required this.dateFieldController,
    required this.clientNameController,
    required this.clientPhoneController,
    required this.clientPhoneFocusNode,
    required this.clientFormKey,
    required this.pickServices,
    required this.isEdit,
    required this.dateFormat,
    required this.onConfirmReservation,
    required this.isFunctionActionAccessible,
    this.itemScrollController,
    this.scrollOffsetController,
    this.itemPositionsListener,
    this.servicesKey,
    this.specialistKey,
    this.clientKey,
    super.key,
  });

  List<Widget> _getListItems(
    BuildContext context,
    TextTheme textTheme,
  ) => <Widget>[
    // POS Readiness Card
    // Only show POS card if we have a POS profile or NearPay is being used
    if (!kIsWeb && Platform.isAndroid)
      BlocBuilder<NewReservationCubit, NewReservationState>(
        buildWhen:
            (NewReservationState previous, NewReservationState current) =>
                previous.posProfile != current.posProfile ||
                previous.posReadinessStatus != current.posReadinessStatus ||
                previous.hasNfc != current.hasNfc ||
                previous.hasNecessaryPermissions !=
                    current.hasNecessaryPermissions ||
                previous.isDeviceActivated != current.isDeviceActivated,
        builder: (BuildContext context, NewReservationState state) =>
            state.posProfile != null ||
                context.read<NewReservationCubit>().nearpayHelper != null
            ? Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                child: PosReadinessCard(
                  state: state,
                  isCurrentUserAdmin: user.role.isAdmin,
                ),
              )
            : const SizedBox.shrink(),
      ),

    // Cashier mode
    if (!isEdit)
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: BlocBuilder<NewReservationCubit, NewReservationState>(
          buildWhen:
              (NewReservationState previous, NewReservationState current) =>
                  previous.cashierMode != current.cashierMode ||
                  previous.requestStatus != current.requestStatus,
          builder: (BuildContext context, NewReservationState state) =>
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (state.requestStatus.isLoading) {
                    return; // Block edits while loading
                  }
                  context.read<NewReservationCubit>().setCashierMode(
                    !state.cashierMode,
                  );
                },
                child: InfoCard(
                  title: Row(
                    spacing: 8,
                    children: <Widget>[
                      Checkbox(
                        value: state.cashierMode,
                        onChanged: state.requestStatus.isLoading
                            ? null
                            : (bool? value) {
                                context
                                    .read<NewReservationCubit>()
                                    .setCashierMode(value ?? false);
                              },
                      ),
                      Expanded(
                        child: Text(
                          LocaleKeys.cashier_mode.tr(),
                          style: textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  body: Row(
                    spacing: 12,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.info_outline_rounded,
                        color: kPrimaryColor,
                      ),
                      Flexible(
                        child: Text(
                          LocaleKeys.cashier_mode_description.tr(),
                          softWrap: true,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: kDarkWhiteColor400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ),
      ),

    // Client
    Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: BlocBuilder<NewReservationCubit, NewReservationState>(
        buildWhen:
            (NewReservationState previous, NewReservationState current) =>
                previous.isClintDataEnabled != current.isClintDataEnabled ||
                previous.requestStatus != current.requestStatus,
        builder: (BuildContext context, NewReservationState state) =>
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (state.requestStatus.isLoading) {
                  return; // Block edits while loading
                }
                context.read<NewReservationCubit>().updateClintAvailability();
              },
              child: InfoCard(
                key: clientKey,
                title: Row(
                  spacing: 8,
                  children: <Widget>[
                    Checkbox(
                      value: state.isClintDataEnabled,
                      onChanged: state.requestStatus.isLoading
                          ? null
                          : (bool? value) {
                              context
                                  .read<NewReservationCubit>()
                                  .updateClintAvailability();
                            },
                    ),
                    Expanded(
                      child: Text(
                        LocaleKeys.customer_information.tr(),
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                body: AnimatedSize(
                  duration: kFastAnimationDuration,
                  curve: Curves.linear,
                  child: AnimatedSwitcher(
                    duration: kFastAnimationDuration,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) =>
                            FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position:
                                    Tween<Offset>(
                                      begin: const Offset(0, -0.3),
                                      end: Offset.zero,
                                    ).animate(
                                      CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeInOut,
                                      ),
                                    ),
                                child: child,
                              ),
                            ),
                    child: state.isClintDataEnabled
                        ? ClientForm(
                            key: const ValueKey('client_form'),
                            clientFormKey: clientFormKey,
                            clientNameController: clientNameController,
                            clientPhoneController: clientPhoneController,
                            clientPhoneFocusNode: clientPhoneFocusNode,
                          )
                        : Container(
                            key: const ValueKey('client_description'),
                            alignment: Alignment.topCenter,
                            child: Row(
                              spacing: 12,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Icon(
                                  Icons.info_outline_rounded,
                                  color: kPrimaryColor,
                                ),
                                Flexible(
                                  child: Text(
                                    LocaleKeys
                                        .add_customer_information_description
                                        .tr(),
                                    softWrap: true,
                                    style: context.textTheme.bodyMedium
                                        ?.copyWith(color: kDarkWhiteColor400),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
      ),
    ),

    // Specialist selection
    if (user.role.isNotSpecialist)
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: InfoCard(
          title: RichText(
            key: specialistKey,
            text: TextSpan(
              text: LocaleKeys.select_specialist.tr(),
              style: textTheme.titleMedium?.copyWith(color: kBlackColor),
              children: <InlineSpan>[
                TextSpan(
                  text: ' *',
                  style: textTheme.titleMedium?.copyWith(color: kRedColor),
                ),
              ],
            ),
          ),
          bodyPadding: const EdgeInsets.all(12),
          body: BlocBuilder<NewReservationCubit, NewReservationState>(
            buildWhen:
                (NewReservationState previous, NewReservationState current) =>
                    previous.availableUsers != current.availableUsers ||
                    previous.selectedSpecialistId !=
                        current.selectedSpecialistId ||
                    previous.requestStatus != current.requestStatus,
            builder: (BuildContext context, NewReservationState state) =>
                state.availableUsers.isBlank
                ? Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      spacing: 16,
                      children: <Widget>[
                        Text(
                          LocaleKeys.you_dont_have_specialists_in_your_salon
                              .tr(),
                          softWrap: true,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: kGrayColor500,
                          ),
                        ),

                        // Show specialists setup sheet
                        BlocBuilder<NewReservationCubit, NewReservationState>(
                          buildWhen:
                              (
                                NewReservationState previous,
                                NewReservationState current,
                              ) =>
                                  previous.availableUsers !=
                                      current.availableUsers ||
                                  previous.availableServices !=
                                      current.availableServices,
                          builder:
                              (
                                BuildContext context,
                                NewReservationState state,
                              ) => ElevatedButton.icon(
                                onPressed: () =>
                                    SalonSetupHelper.showNewSalonSetupSheet(
                                      context,
                                      availableServices:
                                          state.availableServices,
                                      availableUsers: state.availableUsers,
                                    ),
                                icon: const Icon(
                                  Icons.person_add_alt_1_outlined,
                                ),
                                label: Text(LocaleKeys.add_team.tr()),
                              ),
                        ),
                      ],
                    ),
                  )
                : ResponsiveGridList(
                    listViewBuilderOptions: kStaticListViewOptionsRGL,
                    minItemWidth: 120,
                    horizontalGridMargin: 0,
                    verticalGridMargin: 0,
                    verticalGridSpacing: 12,
                    horizontalGridSpacing: 12,
                    maxItemsPerRow: 2,
                    children: state.availableUsers
                        .map(
                          (User specialist) => SmallSpecialistCard(
                            margin: EdgeInsets.zero,
                            specialist: specialist,
                            isSelected:
                                state.selectedSpecialistId == specialist.id,
                            onTap: state.requestStatus.isLoading
                                ? null
                                : () => context
                                      .read<NewReservationCubit>()
                                      .onSelectSpecialist(specialist.id ?? '0'),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ),
      ),

    // Services picker
    if (!isTablet)
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: BlocBuilder<NewReservationCubit, NewReservationState>(
          buildWhen:
              (NewReservationState previous, NewReservationState current) =>
                  previous.foundedServices != current.foundedServices ||
                  previous.foundedServicesPackages !=
                      current.foundedServicesPackages ||
                  previous.availableServices != current.availableServices ||
                  previous.availableServicesPackages !=
                      current.availableServicesPackages ||
                  previous.selectedServicesPackages !=
                      current.selectedServicesPackages ||
                  previous.selectedServices != current.selectedServices ||
                  previous.requestStatus != current.requestStatus,
          builder: (BuildContext context, NewReservationState state) {
            final bool isLoading = state.requestStatus.isLoading;
            final List<AbstractService> selectedServices = <AbstractService>[
              ...state.selectedServicesPackages,
              ...state.selectedServices,
            ];

            return InfoCard(
              key: servicesKey,
              bodyPadding: EdgeInsets.zero,
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Text(LocaleKeys.services.tr()),
                        const Spacer(),
                        if (isEdit && selectedServices.isNotEmpty) ...<Widget>[
                          // Price update indicators
                          Builder(
                            builder: (BuildContext context) {
                              // Check for services with price updates
                              final List<Service> servicesWithPriceUpdates =
                                  state.selectedServices.where((
                                    Service service,
                                  ) {
                                    try {
                                      final Service availableService = state
                                          .availableServices
                                          .firstWhere(
                                            (Service s) => s.id == service.id,
                                          );
                                      return service.price !=
                                          availableService.price;
                                    } catch (_) {
                                      return false;
                                    }
                                  }).toList();

                              // Check for packages with price updates
                              final List<ServicesPackage>
                              packagesWithPriceUpdates = state
                                  .selectedServicesPackages
                                  .where((ServicesPackage package) {
                                    try {
                                      final ServicesPackage availablePackage =
                                          state.availableServicesPackages
                                              .firstWhere(
                                                (ServicesPackage p) =>
                                                    p.id == package.id,
                                              );
                                      return package.price !=
                                          availablePackage.price;
                                    } catch (_) {
                                      return false;
                                    }
                                  })
                                  .toList();

                              final bool hasServicesWithPriceUpdates =
                                  servicesWithPriceUpdates.isNotEmpty;
                              final bool hasPackagesWithPriceUpdates =
                                  packagesWithPriceUpdates.isNotEmpty;
                              final bool hasAnyPriceUpdates =
                                  hasServicesWithPriceUpdates ||
                                  hasPackagesWithPriceUpdates;

                              if (!hasAnyPriceUpdates) {
                                return const SizedBox.shrink();
                              }

                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    // decoration: BoxDecoration(
                                    //   color: kDarkGreenColor.withOpacity(0.1),
                                    //   borderRadius: BorderRadius.circular(4),
                                    //   border: Border.all(
                                    //     color: kDarkGreenColor.withOpacity(0.3),
                                    //     width: 1,
                                    //   ),
                                    // ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.there_are_outdated_prices
                                              .tr(),
                                          style: textTheme.labelSmall?.copyWith(
                                            color: kDarkGreenColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        CustomTooltip(
                                          size: 18,
                                          message: LocaleKeys
                                              .outdated_price_update_info
                                              .tr(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),

                          const Spacer(),
                        ],
                      ],
                    ),
                  ),
                  if (selectedServices.isNotEmpty)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: isLoading
                          ? null
                          : () async {
                              await pickServices(
                                context: context,
                                state: state,
                                currency: currency,
                              );
                            },
                      child: RichText(
                        text: TextSpan(
                          children: <InlineSpan>[
                            const WidgetSpan(
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(end: 8),
                                child: Icon(
                                  Icons.edit_outlined,
                                  color: kPrimaryColor,
                                ),
                              ),
                            ),
                            TextSpan(
                              text: LocaleKeys.edit.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                color: kPrimaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              body: BlocBuilder<NewReservationCubit, NewReservationState>(
                buildWhen:
                    (
                      NewReservationState previous,
                      NewReservationState current,
                    ) =>
                        previous.foundedServices != current.foundedServices ||
                        previous.foundedServicesPackages !=
                            current.foundedServicesPackages ||
                        previous.availableServices !=
                            current.availableServices ||
                        previous.availableServicesPackages !=
                            current.availableServicesPackages ||
                        previous.selectedServicesPackages !=
                            current.selectedServicesPackages ||
                        previous.selectedServices != current.selectedServices ||
                        previous.requestStatus != current.requestStatus,
                builder: (BuildContext context, NewReservationState state) {
                  final String currency = this.currency;
                  final bool isLoading = state.requestStatus.isLoading;

                  Widget child;
                  Key childKey;
                  if (state.availableServices.isBlank &&
                      state.availableServicesPackages.isBlank) {
                    childKey = const ValueKey<String>('no-available');
                    child = Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        spacing: 16,
                        children: <Widget>[
                          Text(
                            LocaleKeys.there_are_no_services.tr(),
                            softWrap: true,
                            style: textTheme.titleMedium?.copyWith(
                              color: kDarkWhiteColor500,
                            ),
                          ),
                          BlocBuilder<NewReservationCubit, NewReservationState>(
                            buildWhen:
                                (
                                  NewReservationState p,
                                  NewReservationState c,
                                ) =>
                                    p.availableUsers != c.availableUsers ||
                                    p.availableServices != c.availableServices,
                            builder:
                                (
                                  BuildContext context,
                                  NewReservationState state,
                                ) => ElevatedButton.icon(
                                  onPressed: () => isLoading
                                      ? null
                                      : SalonSetupHelper.showNewSalonSetupSheet(
                                          context,
                                          availableServices:
                                              state.availableServices,
                                          availableUsers: state.availableUsers,
                                          isServiceFirst: true,
                                        ),
                                  icon: const Icon(Icons.content_cut_rounded),
                                  label: Text(LocaleKeys.add_services.tr()),
                                ),
                          ),
                        ],
                      ),
                    );
                  } else if (selectedServices.isEmpty) {
                    childKey = const ValueKey<String>('no-selected');
                    child = Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 20,
                      ),
                      child: Column(
                        spacing: 20,
                        children: <Widget>[
                          Text(
                            LocaleKeys.there_are_no_services.tr(),
                            softWrap: true,
                            style: textTheme.titleMedium?.copyWith(
                              color: kDarkWhiteColor500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => isLoading
                                ? null
                                : pickServices(
                                    context: context,
                                    state: state,
                                    currency: currency,
                                  ),
                            child: RichText(
                              text: TextSpan(
                                children: <InlineSpan>[
                                  const WidgetSpan(
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.only(
                                        end: 8,
                                      ),
                                      child: Icon(
                                        Icons.add_circle_outline,
                                        color: kDarkGreenColor,
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: LocaleKeys.add_services.tr(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkGreenColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    childKey = ValueKey<String>(
                      'selected-${selectedServices.length}',
                    );
                    child = Column(
                      children: <Widget>[
                        AnimatedSize(
                          duration: kAnimationDuration,
                          curve: Curves.easeInOut,
                          child: AnimatedSwitcher(
                            duration: kAnimationDuration,
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder:
                                (Widget c, Animation<double> a) =>
                                    FadeTransition(
                                      opacity: a,
                                      child: ScaleTransition(
                                        scale: Tween<double>(begin: .95, end: 1)
                                            .animate(
                                              CurvedAnimation(
                                                parent: a,
                                                curve: Curves.easeOutCubic,
                                              ),
                                            ),
                                        child: c,
                                      ),
                                    ),
                            child: ResponsiveGridList(
                              key: ValueKey<int>(selectedServices.length),
                              listViewBuilderOptions: kStaticListViewOptionsRGL,
                              minItemWidth: 240,
                              maxItemsPerRow: 2,
                              horizontalGridMargin: 12,
                              verticalGridMargin: 12,
                              verticalGridSpacing: 12,
                              horizontalGridSpacing: 12,
                              children: selectedServices
                                  .map(
                                    (AbstractService service) => ConstrainedBox(
                                      key: ValueKey<Object>(service),
                                      constraints: const BoxConstraints(
                                        maxWidth: 280,
                                        minWidth: 120,
                                      ),
                                      child: getServiceCard(
                                        context,
                                        textTheme,
                                        service,
                                        currency,
                                        state.requestStatus.isLoading,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(14),
                          color: kPrimaryColor200,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                LocaleKeys.total.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              MoneyText(
                                currency: currency,
                                value: selectedServices.fold<double>(
                                  0,
                                  (double sum, AbstractService s) =>
                                      sum + s.price,
                                ),
                                valueStyle: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return AnimatedSize(
                    duration: kFastAnimationDuration,
                    curve: Curves.easeInOut,
                    child: AnimatedSwitcher(
                      duration: kFastAnimationDuration,
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (Widget c, Animation<double> a) =>
                          FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: const Offset(0, .02),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: a,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: c,
                            ),
                          ),
                      child: KeyedSubtree(key: childKey, child: child),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),

    // Date & Time picker
    Padding(
      padding: EdgeInsets.fromLTRB(14, isEdit ? 14 : 0, 14, 14),
      child: InfoCard(
        title: Text(LocaleKeys.reservation_date.tr()),
        bodyPadding: EdgeInsets.zero,
        body: Column(
          children: <Widget>[
            // Reservation date
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  BlocBuilder<NewReservationCubit, NewReservationState>(
                    builder: (BuildContext context, NewReservationState state) {
                      final DateTime startDate = state.selectedTime;
                      return BorderlessTextField(
                        enabled: false,
                        controller: dateFieldController,
                        onTap: () async {
                          if (state.requestStatus.isLoading) {
                            return; // Block edits while loading
                          }
                          final DateTime? pickedDate =
                              await DateTimeHelper.datePicker(
                                context: context,
                                title: LocaleKeys.reservation_date.tr(),
                                initialDate: startDate,
                              );
                          dateFieldController.text =
                              pickedDate?.formatDate(dateFormat: dateFormat) ??
                              dateFieldController.text;

                          if (pickedDate != null && context.mounted) {
                            context
                                .read<NewReservationCubit>()
                                .updateSelectedDate(
                                  DateTime(
                                    pickedDate.year,
                                    pickedDate.month,
                                    pickedDate.day,
                                  ),
                                );
                          }
                        },
                        labelWidget: RichText(
                          text: TextSpan(
                            text: LocaleKeys.reservation_date.tr(),
                            style: textTheme.titleSmall?.copyWith(
                              color: kBlackColor900,
                            ),
                            children: const <InlineSpan>[kMandatoryField],
                          ),
                        ),
                        suffixWidget: const Icon(
                          Icons.calendar_today_rounded,
                          color: kBlackColor,
                        ),
                        validator: (String? value) => value.isBlank
                            ? LocaleKeys.add_purchase_date.tr()
                            : null,
                      );
                    },
                  ),
                ],
              ),
            ),
            const TimePickerSection(),
          ],
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    Widget mainContent = Column(
      children: <Widget>[
        Expanded(
          child: ScrollablePositionedList.builder(
            itemScrollController: itemScrollController,
            scrollOffsetController: scrollOffsetController,
            itemPositionsListener: itemPositionsListener,
            padding: const EdgeInsets.only(top: 20, bottom: 70),
            itemCount: _getListItems(context, textTheme).length,
            itemBuilder: (BuildContext context, int index) =>
                _getListItems(context, textTheme)[index],
          ),
        ),

        // Action buttons
        SafeArea(
          top: false,
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
            child: BlocBuilder<NewReservationCubit, NewReservationState>(
              builder: (BuildContext context, NewReservationState state) =>
                  state.reservation?.paymentStatus == PaymentStatus.failed
                  ? Row(
                      spacing: 16,
                      children: <Widget>[
                        // Create New Reservation Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => state.requestStatus.isLoading
                                ? null
                                : context
                                      .read<NewReservationCubit>()
                                      .resetForm(),
                            child: Text(
                              LocaleKeys.create_new_appointment.tr(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),

                        // Retry Payment Button
                        Expanded(
                          child: IndicatorButton(
                            text: LocaleKeys.retry.tr(),
                            isLoading: state.requestStatus.isLoading,
                            onLoadingText: LocaleKeys.retrying.tr(),
                            onPressed: () async {
                              // Early return if already loading
                              if (state.requestStatus.isLoading) {
                                return;
                              }

                              if (!isFunctionActionAccessible(context)) {
                                return;
                              }

                              // Check if the client data is enabled and validate the form
                              if (state.isClintDataEnabled) {
                                if (!clientFormKey.currentState!.validate()) {
                                  return;
                                }
                              }
                              onConfirmReservation(
                                context,
                                salonSettings,
                                isRetrying: true,
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  : isEdit
                  ? IndicatorButton(
                      text: LocaleKeys.confirm.tr(),
                      isLoading: state.requestStatus.isLoading,
                      onLoadingText: LocaleKeys.saving_changes.tr(),
                      onPressed: () async {
                        // Early return if already loading
                        if (state.requestStatus.isLoading) {
                          return;
                        }

                        if (!isFunctionActionAccessible(context)) {
                          return;
                        }

                        // Check if the client data is enabled and validate the form
                        if (state.isClintDataEnabled) {
                          if (!clientFormKey.currentState!.validate()) {
                            return;
                          }
                        }
                        onConfirmReservation(context, salonSettings);
                      },
                    )
                  : BlocBuilder<NewReservationCubit, NewReservationState>(
                      buildWhen:
                          (
                            NewReservationState previous,
                            NewReservationState current,
                          ) =>
                              previous.scheduleRequestStatus !=
                                  current.scheduleRequestStatus ||
                              previous.completeRequestStatus !=
                                  current.completeRequestStatus ||
                              previous.selectedTime != current.selectedTime,
                      builder: (BuildContext context, NewReservationState state) => Row(
                        spacing: 16,
                        children: <Widget>[
                          // Complete Reservation Button
                          Expanded(
                            child: IndicatorButton(
                              text: LocaleKeys.complete_and_pay.tr(),
                              isLoading: state.completeRequestStatus.isLoading,
                              isOutlined: true,
                              onLoadingText: LocaleKeys.confirming.tr(),
                              onPressed: () async {
                                // Early return if already loading
                                if (state.scheduleRequestStatus.isLoading ||
                                    state.completeRequestStatus.isLoading) {
                                  return;
                                }

                                if (!isFunctionActionAccessible(context)) {
                                  return;
                                }

                                // Get the current state from the cubit to ensure we have the latest values
                                final NewReservationState currentState = context
                                    .read<NewReservationCubit>()
                                    .state;

                                // Check if the client data is enabled and validate the form
                                if (currentState.isClintDataEnabled) {
                                  if (!clientFormKey.currentState!.validate()) {
                                    return;
                                  }
                                }

                                // Validate required fields BEFORE checking time
                                // Check if specialist is selected
                                if (currentState.selectedSpecialistId == null) {
                                  CustomSnackBar.warning(
                                    context,
                                    message: LocaleKeys.please_select_specialist
                                        .tr(),
                                    actionText: LocaleKeys.select.tr(),
                                    callbacks: ToastificationCallbacks(
                                      onTap: (ToastificationItem snackBar) async {
                                        toastification.dismiss(snackBar);
                                        await NewReservationHelpers._scrollToWidget(
                                          itemScrollController:
                                              itemScrollController,
                                          widgetKey: specialistKey,
                                          servicesKey: servicesKey,
                                          specialistKey: specialistKey,
                                          clientKey: clientKey,
                                          isEdit: isEdit,
                                          isAndroid:
                                              !kIsWeb && Platform.isAndroid,
                                          isTablet:
                                              context.mediaQuery.size.width >
                                              768,
                                          isNotSpecialist:
                                              user.role.isNotSpecialist,
                                        );
                                      },
                                    ),
                                  );
                                  return;
                                }

                                // Check if services are required but not selected
                                final bool isServiceRequiredButNotSelected =
                                    !(salonSettings.enableBookWithoutService) &&
                                    currentState.selectedServices.isEmpty &&
                                    currentState
                                        .selectedServicesPackages
                                        .isEmpty;

                                if (isServiceRequiredButNotSelected) {
                                  CustomSnackBar.warning(
                                    context,
                                    message: LocaleKeys
                                        .you_should_select_service_or_package
                                        .tr(),
                                    actionText: LocaleKeys.select.tr(),
                                    callbacks: ToastificationCallbacks(
                                      onTap: (ToastificationItem snackBar) async {
                                        toastification.dismiss(snackBar);
                                        await NewReservationHelpers._scrollToWidget(
                                          itemScrollController:
                                              itemScrollController,
                                          widgetKey: servicesKey,
                                          servicesKey: servicesKey,
                                          specialistKey: specialistKey,
                                          clientKey: clientKey,
                                          isEdit: isEdit,
                                          isAndroid:
                                              !kIsWeb && Platform.isAndroid,
                                          isTablet:
                                              context.mediaQuery.size.width >
                                              768,
                                          isNotSpecialist:
                                              user.role.isNotSpecialist,
                                        );
                                      },
                                    ),
                                  );
                                  return;
                                }

                                // Check if the selected time is in the future
                                // but don't show a warning if it's the same minute.
                                final DateTime now = DateTime.now();
                                final DateTime selectedTime =
                                    currentState.selectedTime;

                                // Truncate both times to the minute so that
                                // any time within the same minute is treated as "not future"
                                final DateTime nowTruncated = DateTime(
                                  now.year,
                                  now.month,
                                  now.day,
                                  now.hour,
                                  now.minute,
                                );
                                final DateTime selectedTruncated = DateTime(
                                  selectedTime.year,
                                  selectedTime.month,
                                  selectedTime.day,
                                  selectedTime.hour,
                                  selectedTime.minute,
                                );

                                if (selectedTruncated.isAfter(nowTruncated)) {
                                  // Show confirmation sheet for future appointments
                                  final bool?
                                  confirmed = await CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.warning.tr(),
                                    height: 350,
                                    widget: (BuildContext sheetContext) => Center(
                                      child: Column(
                                        spacing: 12,
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: <Widget>[
                                          kGap10,
                                          const Icon(
                                            Icons.warning_amber_rounded,
                                            size: 60,
                                            color: kYellow,
                                          ),

                                          Text(
                                            LocaleKeys
                                                .future_appointment_warning
                                                .tr(),
                                            textAlign: TextAlign.center,
                                            style: Theme.of(
                                              sheetContext,
                                            ).textTheme.titleMedium,
                                          ),
                                          const Spacer(),

                                          // Action buttons
                                          Row(
                                            spacing: 14,
                                            children: <Widget>[
                                              Expanded(
                                                child: ElevatedButton(
                                                  style:
                                                      kElevatedOutlinedButtonTheme,
                                                  onPressed: () {
                                                    Navigator.of(
                                                      sheetContext,
                                                    ).pop(false);
                                                  },
                                                  child: Text(
                                                    LocaleKeys.back.tr(),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.of(
                                                      sheetContext,
                                                    ).pop(true);
                                                  },
                                                  child: Text(
                                                    LocaleKeys.confirm.tr(),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    // onConfirm: (BuildContext ctx) {
                                    //   Navigator.of(ctx).pop(true);
                                    // },
                                    // onCancel: (BuildContext ctx) {
                                    // },
                                    // confirmText: LocaleKeys.confirm.tr(),
                                    // cancelText: LocaleKeys.cancel.tr(),
                                  );

                                  // If user cancelled, don't proceed
                                  if (confirmed != true) {
                                    return;
                                  }
                                }

                                // Update reservation status to completed
                                context
                                    .read<NewReservationCubit>()
                                    .updateReservationStatus(true);

                                // Set loading state for complete button
                                context
                                    .read<NewReservationCubit>()
                                    .updateCompleteRequestStatus(
                                      RequestStatus.loading,
                                    );

                                try {
                                  await onConfirmReservation(
                                    context,
                                    salonSettings,
                                  );

                                  // Reset loading state on success
                                  if (context.mounted) {
                                    context
                                        .read<NewReservationCubit>()
                                        .updateCompleteRequestStatus(
                                          RequestStatus.success,
                                        );
                                  }
                                } catch (e) {
                                  // Reset loading state on error
                                  if (context.mounted) {
                                    context
                                        .read<NewReservationCubit>()
                                        .updateCompleteRequestStatus(
                                          RequestStatus.ready,
                                        );
                                  }
                                }
                              },
                            ),
                          ),

                          // Schedule Reservation Button
                          Expanded(
                            child: IndicatorButton(
                              text: LocaleKeys.schedule_appointment.tr(),
                              isLoading: state.scheduleRequestStatus.isLoading,
                              onLoadingText: LocaleKeys.confirming.tr(),
                              onPressed: () async {
                                // Early return if already loading
                                if (state.scheduleRequestStatus.isLoading ||
                                    state.completeRequestStatus.isLoading) {
                                  return;
                                }

                                if (!isFunctionActionAccessible(context)) {
                                  return;
                                }

                                // Get the current state from the cubit to ensure we have the latest values
                                final NewReservationState currentState = context
                                    .read<NewReservationCubit>()
                                    .state;

                                // Check if the client data is enabled and validate the form
                                if (currentState.isClintDataEnabled) {
                                  if (!clientFormKey.currentState!.validate()) {
                                    return;
                                  }
                                }

                                // Validate required fields BEFORE checking time
                                // Check if specialist is selected
                                if (currentState.selectedSpecialistId == null) {
                                  CustomSnackBar.warning(
                                    context,
                                    message: LocaleKeys.please_select_specialist
                                        .tr(),
                                    actionText: LocaleKeys.select.tr(),
                                    callbacks: ToastificationCallbacks(
                                      onTap: (ToastificationItem snackBar) async {
                                        toastification.dismiss(snackBar);
                                        await NewReservationHelpers._scrollToWidget(
                                          itemScrollController:
                                              itemScrollController,
                                          widgetKey: specialistKey,
                                          servicesKey: servicesKey,
                                          specialistKey: specialistKey,
                                          clientKey: clientKey,
                                          isEdit: isEdit,
                                          isAndroid:
                                              !kIsWeb && Platform.isAndroid,
                                          isTablet:
                                              context.mediaQuery.size.width >
                                              768,
                                          isNotSpecialist:
                                              user.role.isNotSpecialist,
                                        );
                                      },
                                    ),
                                  );
                                  return;
                                }

                                // Check if services are required but not selected
                                final bool isServiceRequiredButNotSelected =
                                    !(salonSettings.enableBookWithoutService) &&
                                    currentState.selectedServices.isEmpty &&
                                    currentState
                                        .selectedServicesPackages
                                        .isEmpty;

                                if (isServiceRequiredButNotSelected) {
                                  CustomSnackBar.warning(
                                    context,
                                    message: LocaleKeys
                                        .you_should_select_service_or_package
                                        .tr(),
                                    actionText: LocaleKeys.select.tr(),
                                    callbacks: ToastificationCallbacks(
                                      onTap: (ToastificationItem snackBar) async {
                                        toastification.dismiss(snackBar);
                                        await NewReservationHelpers._scrollToWidget(
                                          itemScrollController:
                                              itemScrollController,
                                          widgetKey: servicesKey,
                                          servicesKey: servicesKey,
                                          specialistKey: specialistKey,
                                          clientKey: clientKey,
                                          isEdit: isEdit,
                                          isAndroid:
                                              !kIsWeb && Platform.isAndroid,
                                          isTablet:
                                              context.mediaQuery.size.width >
                                              768,
                                          isNotSpecialist:
                                              user.role.isNotSpecialist,
                                        );
                                      },
                                    ),
                                  );
                                  return;
                                }

                                // If the selected time is in the past and the
                                // appointment hasn't been completed yet, warn
                                // the user before scheduling.
                                final DateTime nowForSchedule = DateTime.now();
                                final DateTime selectedForSchedule =
                                    currentState.selectedTime;

                                final DateTime nowTruncatedForSchedule =
                                    DateTime(
                                      nowForSchedule.year,
                                      nowForSchedule.month,
                                      nowForSchedule.day,
                                      nowForSchedule.hour,
                                      nowForSchedule.minute,
                                    );
                                final DateTime selectedTruncatedForSchedule =
                                    DateTime(
                                      selectedForSchedule.year,
                                      selectedForSchedule.month,
                                      selectedForSchedule.day,
                                      selectedForSchedule.hour,
                                      selectedForSchedule.minute,
                                    );

                                if (selectedTruncatedForSchedule.isBefore(
                                  nowTruncatedForSchedule,
                                )) {
                                  final bool?
                                  proceed = await CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.warning.tr(),
                                    height: 350,
                                    widget: (BuildContext sheetContext) => Center(
                                      child: Column(
                                        spacing: 12,
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: <Widget>[
                                          kGap10,
                                          const Icon(
                                            Icons.warning_amber_rounded,
                                            size: 60,
                                            color: kYellow,
                                          ),

                                          Text(
                                            LocaleKeys.past_appointment_warning
                                                .tr(),
                                            textAlign: TextAlign.center,
                                            style: Theme.of(
                                              sheetContext,
                                            ).textTheme.titleMedium,
                                          ),
                                          const Spacer(),

                                          // Action buttons
                                          Row(
                                            spacing: 14,
                                            children: <Widget>[
                                              Expanded(
                                                child: ElevatedButton(
                                                  style:
                                                      kElevatedOutlinedButtonTheme,
                                                  onPressed: () {
                                                    Navigator.of(
                                                      sheetContext,
                                                    ).pop(false);
                                                  },
                                                  child: Text(
                                                    LocaleKeys.back.tr(),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.of(
                                                      sheetContext,
                                                    ).pop(true);
                                                  },
                                                  child: Text(
                                                    LocaleKeys.confirm.tr(),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );

                                  if (proceed != true) {
                                    return;
                                  }
                                }

                                // Update reservation status to scheduled (not completed)
                                context
                                    .read<NewReservationCubit>()
                                    .updateReservationStatus(false);

                                // Set loading state for schedule button
                                context
                                    .read<NewReservationCubit>()
                                    .updateScheduleRequestStatus(
                                      RequestStatus.loading,
                                    );

                                try {
                                  await onConfirmReservation(
                                    context,
                                    salonSettings,
                                  );

                                  // Reset loading state on success
                                  if (context.mounted) {
                                    context
                                        .read<NewReservationCubit>()
                                        .updateScheduleRequestStatus(
                                          RequestStatus.success,
                                        );
                                  }
                                } catch (e) {
                                  // Reset loading state on error
                                  if (context.mounted) {
                                    context
                                        .read<NewReservationCubit>()
                                        .updateScheduleRequestStatus(
                                          RequestStatus.ready,
                                        );
                                  }
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ],
    );

    if (isTablet) {
      return Row(
        spacing: 16,
        children: <Widget>[
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: mainContent,
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              key: servicesKey,
              child: ServicesPickerWidget(
                currency: currency,
                pickServices: pickServices,
              ),
            ),
          ),
        ],
      );
    } else {
      return mainContent;
    }
  }

  Widget getServiceCard(
    BuildContext context,
    TextTheme textTheme,
    AbstractService service,
    String currency,
    bool readOnly,
  ) => ServiceListTile(
    currency: currency,
    service: service,
    isSelected: true,
    trailing: IconButton(
      icon: const Icon(Icons.remove_circle, color: kRedColor),
      onPressed: readOnly
          ? null
          : () => service is Service
                ? context.read<NewReservationCubit>().onSelectService(service)
                : service is ServicesPackage
                ? context.read<NewReservationCubit>().onSelectServicesPackage(
                    service,
                  )
                : null,
    ),
  );
}
