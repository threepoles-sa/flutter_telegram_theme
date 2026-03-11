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
  final ReservationAction reservationAction;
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
  late final bool isEdit = reservationAction.isUpdate;

  NewReservationMainLayout({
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
    required this.reservationAction,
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

  final GlobalKey<TooltipState> cashierTooltipKey = GlobalKey<TooltipState>();

  List<Widget> _getListItems(BuildContext context, TextTheme textTheme) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    return <Widget>[
      // POS Readiness Card
      // Only show POS card if we have a POS profile or NearPay is being used
      if (!kIsWeb && Platform.isAndroid)
        Skeleton.keep(
          child: BlocBuilder<NewReservationCubit, NewReservationState>(
            buildWhen:
                (NewReservationState previous, NewReservationState current) =>
                    previous.posProfile != current.posProfile ||
                    previous.posReadinessStatus != current.posReadinessStatus ||
                    previous.hasNfc != current.hasNfc ||
                    previous.hasNecessaryPermissions !=
                        current.hasNecessaryPermissions ||
                    previous.isDeviceActivated != current.isDeviceActivated,
            builder: (BuildContext context, NewReservationState state) =>
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                  child: PosReadinessCard(state: state),
                ),
          ),
        ),

      // Cashier mode
      reservationAction.isCreate
          ? Skeleton.keep(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: BlocBuilder<NewReservationCubit, NewReservationState>(
                  buildWhen:
                      (
                        NewReservationState previous,
                        NewReservationState current,
                      ) =>
                          previous.cashierMode != current.cashierMode ||
                          previous.requestStatus != current.requestStatus,
                  builder: (BuildContext context, NewReservationState state) =>
                      Builder(
                        builder: (BuildContext context) => FeatureToggleCard(
                          availabilityNotifier: ValueNotifier<bool?>(true),
                          isContextEnabled: true,
                          value: state.cashierMode,
                          isLoading: state.requestStatus.isLoading,
                          onChanged: (bool val) {
                            context.read<NewReservationCubit>().setCashierMode(
                              !state.cashierMode,
                            );
                            if (val) {
                              cashierTooltipKey.currentState
                                  ?.ensureTooltipVisible();
                            }
                          },
                          title: LocaleKeys.cashier_mode.tr(),
                          headerSuffix: CustomTooltip(
                            tooltipKey: cashierTooltipKey,
                            message: LocaleKeys.cashier_mode_description.tr(),
                            showDuration: const Duration(seconds: 2),
                            size: 26,
                          ),
                          onTap: () => context
                              .read<NewReservationCubit>()
                              .setCashierMode(!state.cashierMode),
                          icon: const Icon(Icons.point_of_sale),
                          // subtitleResolver:
                          //     (bool canUse, bool isAvailable, bool isChecking) =>
                          //         LocaleKeys.cashier_mode_description.tr(),
                        ),
                      ),
                ), // close BlocBuilder
              ),
            )
          : kGap14,

      // Client
      Skeleton.keep(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: BlocBuilder<NewReservationCubit, NewReservationState>(
            buildWhen:
                (NewReservationState previous, NewReservationState current) =>
                    previous.requestStatus != current.requestStatus,
            builder: (BuildContext context, NewReservationState state) {
              final AppColors appColors = Theme.of(
                context,
              ).extension<AppColors>()!;
              return InfoCard(
                key: clientKey,
                titleBackgroundColor: appColors.infoCardHeader,
                backgroundColor: appColors.surface,
                title: Text(
                  LocaleKeys.customer_information.tr(),
                  style: textTheme.titleMedium,
                ),
                body: ClientForm(
                  clientFormKey: clientFormKey,
                  clientNameController: clientNameController,
                  clientPhoneController: clientPhoneController,
                  clientPhoneFocusNode: clientPhoneFocusNode,
                ),
              );
            },
          ),
        ),
      ),

      // Specialist selection
      // Show specialist selector when creation isn't restricted to the creating user.
      // Parts cannot import libraries, so this relies on the parent library
      // (`new_reservation_view.dart`) to import `PermissionHelper`.
      if (PermissionHelper.hasPermission(
        PermissionKey.createAppointmentForAllUsers,
      ))
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: BlocBuilder<NewReservationCubit, NewReservationState>(
            buildWhen:
                (NewReservationState previous, NewReservationState current) =>
                    previous.requestStatus != current.requestStatus ||
                    previous.moduleStatus != current.moduleStatus,
            builder: (BuildContext context, NewReservationState state) => Skeletonizer(
              enabled:
                  state.moduleStatus.isLoading &&
                  (state.availableUsers == null ||
                      state.availableUsers.isBlank),
              child: InfoCard(
                titleBackgroundColor: appColors.infoCardHeader,
                backgroundColor: appColors.surface,
                title: Skeleton.keep(
                  child: RichText(
                    key: specialistKey,
                    text: TextSpan(
                      text: LocaleKeys.select_specialist.tr(),
                      style: textTheme.titleMedium?.copyWith(
                        color: appColors.onSurface,
                      ),
                      children: <InlineSpan>[
                        TextSpan(
                          text: ' *',
                          style: textTheme.titleMedium?.copyWith(
                            color: appColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                bodyPadding: const EdgeInsets.all(12),
                body: BlocBuilder<NewReservationCubit, NewReservationState>(
                  buildWhen:
                      (
                        NewReservationState previous,
                        NewReservationState current,
                      ) =>
                          previous.availableUsers != current.availableUsers ||
                          previous.selectedSpecialistId !=
                              current.selectedSpecialistId ||
                          previous.moduleStatus != current.moduleStatus ||
                          previous.requestStatus != current.requestStatus,
                  builder: (BuildContext context, NewReservationState state) {
                    final bool shouldShimmer =
                        state.moduleStatus.isLoading &&
                        (state.availableUsers == null ||
                            state.availableUsers.isBlank);
                    final List<User> displayUsers = shouldShimmer
                        ? List<User>.generate(4, (_) => DummyData.users.first)
                        : (state.availableUsers ?? const <User>[]);

                    return displayUsers.isBlank
                        ? Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              spacing: 16,
                              children: <Widget>[
                                Text(
                                  LocaleKeys
                                      .you_dont_have_specialists_in_your_salon
                                      .tr(),
                                  softWrap: true,
                                  maxLines: 3,
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: appColors.onSurfaceDisabled,
                                  ),
                                ),

                                // Show specialists setup sheet
                                BlocBuilder<
                                  NewReservationCubit,
                                  NewReservationState
                                >(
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
                                              availableUsers:
                                                  state.availableUsers,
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
                            children: displayUsers
                                .map(
                                  (User specialist) => SmallSpecialistCard(
                                    margin: EdgeInsets.zero,
                                    specialist: specialist,
                                    isSelected:
                                        state.selectedSpecialistId ==
                                        specialist.id,
                                    onTap: state.requestStatus.isLoading
                                        ? null
                                        : () => context
                                              .read<NewReservationCubit>()
                                              .onSelectSpecialist(
                                                specialist.id ?? '0',
                                              ),
                                  ),
                                )
                                .toList(),
                          );
                  },
                ),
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
                    previous.requestStatus != current.requestStatus ||
                    previous.moduleStatus != current.moduleStatus,
            builder: (BuildContext context, NewReservationState state) {
              final bool isLoading = state.requestStatus.isLoading;
              final bool shouldShimmer =
                  state.moduleStatus.isLoading &&
                  (state.availableServices == null ||
                      state.availableServices.isBlank) &&
                  (state.availableServicesPackages == null ||
                      state.availableServicesPackages.isBlank);
              final List<Service> dummyServices = List<Service>.generate(
                3,
                (int index) => DummyData.services.first,
              );
              final List<ServicesPackage> dummyPackages =
                  List<ServicesPackage>.generate(
                    1,
                    (int index) => DummyData.servicesPackages.first,
                  );
              final List<Service> displayAvailableServices = shouldShimmer
                  ? dummyServices
                  : (state.availableServices ?? const <Service>[]);
              final List<ServicesPackage> displayAvailablePackages =
                  shouldShimmer
                  ? dummyPackages
                  : (state.availableServicesPackages ??
                        const <ServicesPackage>[]);
              final List<AbstractService> selectedServices = shouldShimmer
                  ? <AbstractService>[...dummyPackages, ...dummyServices]
                  : <AbstractService>[
                      ...state.selectedServicesPackages,
                      ...state.selectedServices,
                    ];

              return Skeletonizer(
                enabled: shouldShimmer,
                child: InfoCard(
                  key: servicesKey,
                  titleBackgroundColor: appColors.infoCardHeader,
                  backgroundColor: appColors.surface,
                  bodyPadding: EdgeInsets.zero,
                  title: Skeleton.keep(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              Text(LocaleKeys.services.tr()),
                              const Spacer(),
                              if (reservationAction.isUpdate &&
                                  selectedServices.isNotEmpty) ...<Widget>[
                                // Price update indicators
                                Builder(
                                  builder: (BuildContext context) {
                                    // Check for services with price updates
                                    final List<Service>
                                    servicesWithPriceUpdates = state
                                        .selectedServices
                                        .where((Service service) {
                                          try {
                                            final Service? availableService =
                                                state.availableServices
                                                    ?.firstWhere(
                                                      (Service s) =>
                                                          s.id == service.id,
                                                    );
                                            return availableService != null &&
                                                service.price !=
                                                    availableService.price;
                                          } catch (_) {
                                            return false;
                                          }
                                        })
                                        .toList();

                                    // Check for packages with price updates
                                    final List<ServicesPackage>
                                    packagesWithPriceUpdates = state
                                        .selectedServicesPackages
                                        .where((ServicesPackage package) {
                                          try {
                                            final ServicesPackage?
                                            availablePackage = state
                                                .availableServicesPackages
                                                ?.firstWhere(
                                                  (ServicesPackage p) =>
                                                      p.id == package.id,
                                                );
                                            return availablePackage != null &&
                                                package.price !=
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
                                                LocaleKeys
                                                    .there_are_outdated_prices
                                                    .tr(),
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                      color: appColors.success,
                                                      fontWeight:
                                                          FontWeight.w600,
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
                                  WidgetSpan(
                                    child: Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        end: 8,
                                      ),
                                      child: Skeleton.keep(
                                        child: Icon(
                                          Icons.edit_outlined,
                                          color: appColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: LocaleKeys.edit.tr(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: appColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  body: BlocBuilder<NewReservationCubit, NewReservationState>(
                    buildWhen:
                        (
                          NewReservationState previous,
                          NewReservationState current,
                        ) =>
                            previous.foundedServices !=
                                current.foundedServices ||
                            previous.foundedServicesPackages !=
                                current.foundedServicesPackages ||
                            previous.availableServices !=
                                current.availableServices ||
                            previous.availableServicesPackages !=
                                current.availableServicesPackages ||
                            previous.selectedServicesPackages !=
                                current.selectedServicesPackages ||
                            previous.selectedServices !=
                                current.selectedServices ||
                            previous.requestStatus != current.requestStatus,
                    builder: (BuildContext context, NewReservationState state) {
                      final String currency = this.currency;
                      final bool isLoading = state.requestStatus.isLoading;

                      Widget child;
                      Key childKey;
                      if (displayAvailableServices.isBlank &&
                          displayAvailablePackages.isBlank) {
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
                                  color: appColors.onSurfaceDisabled,
                                ),
                              ),
                              BlocBuilder<
                                NewReservationCubit,
                                NewReservationState
                              >(
                                buildWhen:
                                    (
                                      NewReservationState p,
                                      NewReservationState c,
                                    ) =>
                                        p.availableUsers != c.availableUsers ||
                                        p.availableServices !=
                                            c.availableServices,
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
                                              availableUsers:
                                                  state.availableUsers,
                                              isServiceFirst: true,
                                            ),
                                      icon: const Icon(
                                        Icons.content_cut_rounded,
                                      ),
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
                                  color: appColors.onSurfaceDisabled,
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
                                      WidgetSpan(
                                        child: Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                                end: 8,
                                              ),
                                          child: Icon(
                                            Icons.add_circle_outline,
                                            color: appColors.success,
                                          ),
                                        ),
                                      ),
                                      TextSpan(
                                        text: LocaleKeys.add_services.tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: appColors.success,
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
                                            scale:
                                                Tween<double>(
                                                  begin: .95,
                                                  end: 1,
                                                ).animate(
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
                                  listViewBuilderOptions:
                                      kStaticListViewOptionsRGL,
                                  minItemWidth: 240,
                                  maxItemsPerRow: 2,
                                  horizontalGridMargin: 12,
                                  verticalGridMargin: 12,
                                  verticalGridSpacing: 12,
                                  horizontalGridSpacing: 12,
                                  children: selectedServices
                                      .map(
                                        (AbstractService service) =>
                                            ConstrainedBox(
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
                              color: appColors.primaryContainer,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                ),
              );
            },
          ),
        ),

      // Date & Time picker
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Skeleton.keep(
          child: InfoCard(
            titleBackgroundColor: appColors.infoCardHeader,
            backgroundColor: appColors.surface,
            title: Column(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(LocaleKeys.reservation_date.tr()),
                const SalonTimezoneNotice(),
              ],
            ),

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
                        builder:
                            (BuildContext context, NewReservationState state) {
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
                                      pickedDate?.formatDate(
                                        dateFormat: dateFormat,
                                      ) ??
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
                                      color: appColors.onSurfaceSecondary,
                                    ),
                                    children: const <InlineSpan>[
                                      kMandatoryField,
                                    ],
                                  ),
                                ),
                                suffixWidget: Skeleton.keep(
                                  child: Icon(
                                    Icons.calendar_today_rounded,
                                    color: appColors.onSurface,
                                  ),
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
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    final List<Widget> viewListItems = _getListItems(context, textTheme);

    Widget mainContent = Column(
      children: <Widget>[
        Expanded(
          child: ScrollablePositionedList.builder(
            itemScrollController: itemScrollController,
            scrollOffsetController: scrollOffsetController,
            itemPositionsListener: itemPositionsListener,
            padding: const EdgeInsets.only(top: 20, bottom: 70),
            itemCount: viewListItems.length,
            itemBuilder: (BuildContext context, int index) =>
                viewListItems[index],
          ),
        ),

        // Action buttons
        SafeArea(
          top: false,
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
            child: BlocBuilder<NewReservationCubit, NewReservationState>(
              builder: (BuildContext context, NewReservationState state) => Skeleton.keep(
                child: state.reservation?.paymentStatus == PaymentStatus.failed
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

                                final bool hasAnyClientInput =
                                    clientNameController.text
                                        .trim()
                                        .isNotEmpty ||
                                    clientPhoneController.text
                                        .trim()
                                        .isNotEmpty;
                                if (hasAnyClientInput &&
                                    !(clientFormKey.currentState?.validate() ??
                                        true)) {
                                  return;
                                }

                                // Get the current state from the cubit to ensure we have the latest values
                                final NewReservationState currentState = context
                                    .read<NewReservationCubit>()
                                    .state;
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
                                          isNotSpecialist: !user.roles.any(
                                            (UserRole r) => r.isSpecialist,
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                  return;
                                }

                                // Time verification moved to
                                // `NewReservationHelpers.onConfirmReservation`.
                                // (Handled as the final verification step.)

                                // Time verification moved to
                                // `NewReservationHelpers.onConfirmReservation`.
                                // (Handled as the final verification step.)

                                // Update reservation status to scheduled (not completed)
                                context
                                    .read<NewReservationCubit>()
                                    .updateReservationStatus(false);

                                // Track schedule button click (only for new appointments)
                                if (!isEdit &&
                                    GetIt.I.isRegistered<EventSender>()) {
                                  GetIt.I<EventSender>().addEvent(
                                    AnalyticsEvent(
                                      ShareekEventTags
                                          .instance
                                          .scheduleNewAppointmentClicked,
                                    ),
                                  );
                                }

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
                      )
                    : reservationAction.isConfirm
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

                          if (GetIt.I.isRegistered<EventSender>()) {
                            GetIt.I<EventSender>().addEvent(
                              AnalyticsEvent(
                                ShareekEventTags.instance.confirmClicked,
                              ),
                            );
                          }

                          final bool hasAnyClientInput =
                              clientNameController.text.trim().isNotEmpty ||
                              clientPhoneController.text.trim().isNotEmpty;
                          if (hasAnyClientInput &&
                              !(clientFormKey.currentState?.validate() ??
                                  true)) {
                            return;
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
                                isLoading:
                                    state.completeRequestStatus.isLoading,
                                outlined: true,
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
                                  final NewReservationState currentState =
                                      context.read<NewReservationCubit>().state;

                                  final bool hasAnyClientInput =
                                      clientNameController.text
                                          .trim()
                                          .isNotEmpty ||
                                      clientPhoneController.text
                                          .trim()
                                          .isNotEmpty;
                                  if (hasAnyClientInput &&
                                      !(clientFormKey.currentState
                                              ?.validate() ??
                                          true)) {
                                    return;
                                  }

                                  // Validate required fields BEFORE checking time
                                  // Check if specialist is selected
                                  if (currentState.selectedSpecialistId ==
                                      null) {
                                    CustomSnackBar.warning(
                                      context,
                                      message: LocaleKeys
                                          .please_select_specialist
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
                                            isNotSpecialist: !user.roles.any(
                                              (UserRole r) => r.isSpecialist,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                    return;
                                  }

                                  // Check if services are required but not selected
                                  final bool isServiceRequiredButNotSelected =
                                      // !(salonSettings
                                      //     .enableBookWithoutService) &&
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
                                            isNotSpecialist: !user.roles.any(
                                              (UserRole r) => r.isSpecialist,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                    return;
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
                                isLoading:
                                    state.scheduleRequestStatus.isLoading,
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
                                  final NewReservationState currentState =
                                      context.read<NewReservationCubit>().state;

                                  final bool hasAnyClientInput =
                                      clientNameController.text
                                          .trim()
                                          .isNotEmpty ||
                                      clientPhoneController.text
                                          .trim()
                                          .isNotEmpty;
                                  if (hasAnyClientInput &&
                                      !(clientFormKey.currentState
                                              ?.validate() ??
                                          true)) {
                                    return;
                                  }

                                  // Validate required fields BEFORE checking time
                                  // Check if specialist is selected
                                  if (currentState.selectedSpecialistId ==
                                      null) {
                                    CustomSnackBar.warning(
                                      context,
                                      message: LocaleKeys
                                          .please_select_specialist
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
                                            isNotSpecialist: !user.roles.any(
                                              (UserRole r) => r.isSpecialist,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                    return;
                                  }

                                  // Time verification moved to
                                  // `NewReservationHelpers.onConfirmReservation`.
                                  // (Handled as the final verification step.)

                                  // Time verification moved to
                                  // `NewReservationHelpers.onConfirmReservation`.
                                  // (Handled as the final verification step.)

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
      icon: Icon(Icons.remove_circle, color: context.appColors.error),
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
