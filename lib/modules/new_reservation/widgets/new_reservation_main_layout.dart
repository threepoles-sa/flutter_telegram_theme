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
  }) pickServices;
  final Future<void> Function(BuildContext, SalonSettings, {bool isRetrying})
      onConfirmReservation;
  final bool Function(BuildContext) isFunctionActionAccessible;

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
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    Widget mainContent = Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 20, bottom: 70),
            children: <Widget>[
              // POS Readiness Card
              // Only show POS card if we have a POS profile or NearPay is being used
              if (Platform.isAndroid)
                BlocBuilder<NewReservationCubit, NewReservationState>(
                  buildWhen: (
                    NewReservationState previous,
                    NewReservationState current,
                  ) =>
                      previous.posProfile != current.posProfile ||
                      previous.posReadinessStatus !=
                          current.posReadinessStatus ||
                      previous.hasNfc != current.hasNfc ||
                      previous.hasNecessaryPermissions !=
                          current.hasNecessaryPermissions ||
                      previous.isDeviceActivated != current.isDeviceActivated,
                  builder: (
                    BuildContext context,
                    NewReservationState state,
                  ) =>
                      state.posProfile != null ||
                              context
                                      .read<NewReservationCubit>()
                                      .nearpayHelper !=
                                  null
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
                    buildWhen: (
                      NewReservationState previous,
                      NewReservationState current,
                    ) =>
                        previous.cashierMode != current.cashierMode,
                    builder: (
                      BuildContext context,
                      NewReservationState state,
                    ) =>
                        GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context
                          .read<NewReservationCubit>()
                          .setCashierMode(!state.cashierMode),
                      child: InfoCard(
                        title: Row(
                          spacing: 8,
                          children: <Widget>[
                            Checkbox(
                              value: state.cashierMode,
                              onChanged: (bool? value) {
                                context
                                    .read<NewReservationCubit>()
                                    .setCashierMode(
                                      value ?? false,
                                    );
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
                              child: Column(
                                spacing: 6,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    LocaleKeys.cashier_mode.tr(),
                                    style: context.textTheme.titleMedium,
                                  ),
                                  Text(
                                    LocaleKeys.cashier_mode_description.tr(),
                                    softWrap: true,
                                    style:
                                        context.textTheme.bodyMedium?.copyWith(
                                      color: kDarkWhiteColor400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Date & Time picker
              Padding(
                padding: EdgeInsets.fromLTRB(14, isEdit ? 14 : 0, 14, 14),
                child: InfoCard(
                  title: Text(LocaleKeys.reservation_date.tr()),
                  body: Column(
                    children: <Widget>[
                      // Reservation status is done or not
                      Center(
                        child: BlocBuilder<NewReservationCubit,
                            NewReservationState>(
                          buildWhen: (
                            NewReservationState previous,
                            NewReservationState current,
                          ) =>
                              previous.isDone != current.isDone,
                          builder: (
                            BuildContext context,
                            NewReservationState state,
                          ) =>
                              Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            child: ToggleButtons(
                              isSelected: <bool>[
                                state.isDone,
                                !state.isDone,
                              ],
                              onPressed: (int selected) => context
                                  .read<NewReservationCubit>()
                                  .updateReservationStatus(
                                    selected == 0,
                                  ),
                              children: <Widget>[
                                ToggleOption(
                                  isSelected: state.isDone,
                                  title: LocaleKeys.completed.tr(),
                                  minWidth: size.width * .25,
                                ),
                                ToggleOption(
                                  isSelected: !state.isDone,
                                  title: LocaleKeys.new_word.tr(),
                                  minWidth: size.width * .25,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Reservation date
                      Padding(
                        padding: widgetPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            BlocBuilder<NewReservationCubit,
                                NewReservationState>(
                              builder: (
                                BuildContext context,
                                NewReservationState state,
                              ) {
                                final DateTime startDate = state.selectedTime;
                                return BorderlessTextField(
                                  enabled: false,
                                  controller: dateFieldController,
                                  onTap: () async {
                                    final DateTime? pickedDate =
                                        await DateTimeHelper.datePicker(
                                      context: context,
                                      title: LocaleKeys.reservation_date.tr(),
                                      initialDate: startDate,
                                      maxDate: DateTime.now(),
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
                                        color: kBlackColor900,
                                      ),
                                      children: const <InlineSpan>[
                                        kMandatoryField,
                                      ],
                                    ),
                                  ),
                                  suffixWidget: const Icon(
                                    Icons.calendar_today_rounded,
                                    color: kBlackColor,
                                  ),
                                  validator: (
                                    String? value,
                                  ) =>
                                      value.isBlank
                                          ? LocaleKeys.add_purchase_date.tr()
                                          : null,
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      // Time
                      Theme(
                        data: ThemeData(
                          cupertinoOverrideTheme: CupertinoThemeData(
                            primaryColor: kPrimaryColor,
                            brightness: Brightness.light,
                            textTheme: CupertinoTextThemeData(
                              textStyle: textTheme.titleLarge?.copyWith(
                                color: kRedColor,
                              ),
                              dateTimePickerTextStyle:
                                  textTheme.titleLarge?.copyWith(
                                color: kPrimaryColor,
                                decorationColor: kPrimaryColor,
                              ),
                            ),
                          ),
                        ),
                        child: Localizations(
                          locale: kEnLocale,
                          delegates: const <LocalizationsDelegate<dynamic>>[
                            GlobalMaterialLocalizations.delegate,
                            GlobalWidgetsLocalizations.delegate,
                            GlobalCupertinoLocalizations.delegate,
                          ],
                          child: SizedBox(
                            height: 300,
                            child: ScrollConfiguration(
                              behavior: kIsWeb
                                  ? const ScrollBehavior().copyWith(
                                      dragDevices: <PointerDeviceKind>{
                                        PointerDeviceKind.mouse,
                                      },
                                    )
                                  : const ScrollBehavior(),
                              child: BlocBuilder<NewReservationCubit,
                                  NewReservationState>(
                                buildWhen: (
                                  NewReservationState previous,
                                  NewReservationState current,
                                ) =>
                                    previous.selectedTime !=
                                        current.selectedTime ||
                                    previous.isSelectedTimeAuto !=
                                        current.isSelectedTimeAuto,
                                builder: (
                                  BuildContext context,
                                  NewReservationState state,
                                ) =>
                                    NotificationListener<ScrollNotification>(
                                  child: CupertinoDatePicker(
                                    key: state.isSelectedTimeAuto
                                        ? ValueKey<DateTime>(
                                            state.selectedTime,
                                          )
                                        : const ValueKey<String>(
                                            'timePicker',
                                          ),
                                    initialDateTime: state.selectedTime,
                                    use24hFormat: false,
                                    mode: CupertinoDatePickerMode.time,
                                    onDateTimeChanged: (
                                      DateTime dateTime,
                                    ) =>
                                        context
                                            .read<NewReservationCubit>()
                                            .updateSelectedTime(
                                              dateTime,
                                            ),
                                  ),
                                  onNotification: (
                                    ScrollNotification value,
                                  ) {
                                    value is ScrollUpdateNotification ||
                                            value is ScrollStartNotification ||
                                            value is OverscrollNotification
                                        ? context
                                            .read<NewReservationCubit>()
                                            .onTimeChange()
                                        : context
                                            .read<NewReservationCubit>()
                                            .validateForm(
                                              null,
                                            );
                                    return false;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Client
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: BlocBuilder<NewReservationCubit, NewReservationState>(
                  buildWhen: (
                    NewReservationState previous,
                    NewReservationState current,
                  ) =>
                      previous.isClintDataEnabled != current.isClintDataEnabled,
                  builder: (
                    BuildContext context,
                    NewReservationState state,
                  ) =>
                      GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context
                        .read<NewReservationCubit>()
                        .updateClintAvailability(),
                    child: InfoCard(
                      title: Row(
                        spacing: 8,
                        children: <Widget>[
                          Checkbox(
                            value: state.isClintDataEnabled,
                            onChanged: (bool? value) {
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
                              position: Tween<Offset>(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      const Icon(
                                        Icons.info_outline_rounded,
                                        color: kPrimaryColor,
                                      ),
                                      Flexible(
                                        child: Column(
                                          spacing: 6,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              LocaleKeys.customer_information
                                                  .tr(),
                                              style:
                                                  context.textTheme.titleMedium,
                                            ),
                                            Text(
                                              LocaleKeys
                                                  .add_customer_information_description
                                                  .tr(),
                                              softWrap: true,
                                              style: context
                                                  .textTheme.bodyMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor400,
                                              ),
                                            ),
                                          ],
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
                      text: TextSpan(
                        text: LocaleKeys.select_specialist.tr(),
                        style: textTheme.titleMedium?.copyWith(
                          color: kBlackColor,
                        ),
                        children: <InlineSpan>[
                          TextSpan(
                            text: ' *',
                            style: textTheme.titleMedium?.copyWith(
                              color: kRedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    bodyPadding: const EdgeInsets.all(12),
                    body: BlocBuilder<NewReservationCubit, NewReservationState>(
                      buildWhen: (
                        NewReservationState previous,
                        NewReservationState current,
                      ) =>
                          previous.availableUsers != current.availableUsers ||
                          previous.selectedSpecialistId !=
                              current.selectedSpecialistId,
                      builder: (
                        BuildContext context,
                        NewReservationState state,
                      ) =>
                          state.availableUsers.isBlank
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
                                          color: kGrayColor500,
                                        ),
                                      ),

                                      // Show specialists setup sheet
                                      BlocBuilder<NewReservationCubit,
                                          NewReservationState>(
                                        buildWhen: (
                                          NewReservationState previous,
                                          NewReservationState current,
                                        ) =>
                                            previous.availableUsers !=
                                                current.availableUsers ||
                                            previous.availableServices !=
                                                current.availableServices,
                                        builder: (
                                          BuildContext context,
                                          NewReservationState state,
                                        ) =>
                                            ElevatedButton.icon(
                                          onPressed: () => SalonSetupHelper
                                              .showNewSalonSetupSheet(
                                            context,
                                            availableServices:
                                                state.availableServices,
                                            availableUsers: <User>[],
                                          ),
                                          icon: const Icon(
                                            Icons.person_add_alt_1_outlined,
                                          ),
                                          label: Text(
                                            LocaleKeys.add_specialists.tr(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ResponsiveGridList(
                                  listViewBuilderOptions:
                                      kStaticListViewOptionsRGL,
                                  minItemWidth: 120,
                                  horizontalGridMargin: 0,
                                  verticalGridMargin: 0,
                                  verticalGridSpacing: 12,
                                  horizontalGridSpacing: 12,
                                  maxItemsPerRow: 2,
                                  children: state.availableUsers
                                      .map(
                                        (User specialist) =>
                                            SmallSpecialistCard(
                                          margin: EdgeInsets.zero,
                                          specialist: specialist,
                                          isSelected:
                                              state.selectedSpecialistId ==
                                                  specialist.id,
                                          onTap: () => context
                                              .read<NewReservationCubit>()
                                              .onSelectSpecialist(
                                                specialist.id ?? '0',
                                              ),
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
                  padding: const EdgeInsets.fromLTRB(
                    14,
                    0,
                    14,
                    14,
                  ),
                  child: BlocBuilder<NewReservationCubit, NewReservationState>(
                    buildWhen: (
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
                    builder: (
                      BuildContext context,
                      NewReservationState state,
                    ) {
                      final bool isLoading = state.requestStatus.isLoading;
                      final List<AbstractService> selectedServices =
                          <AbstractService>[
                        ...state.selectedServicesPackages,
                        ...state.selectedServices,
                      ];

                      return Column(
                        spacing: 16,
                        children: <Widget>[
                          // Services
                          InfoCard(
                            bodyPadding: EdgeInsets.zero,
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(LocaleKeys.services.tr()),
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
                                              padding:
                                                  EdgeInsetsDirectional.only(
                                                end: 8,
                                              ),
                                              child: Icon(
                                                Icons.edit_outlined,
                                                color: kPrimaryColor,
                                              ),
                                            ),
                                          ),
                                          TextSpan(
                                            text: LocaleKeys.edit.tr(),
                                            style:
                                                textTheme.titleMedium?.copyWith(
                                              color: kPrimaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            body: state.availableServices.isBlank &&
                                    state.availableServicesPackages.isBlank
                                ? Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      spacing: 16,
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.there_are_no_services.tr(),
                                          softWrap: true,
                                          style:
                                              textTheme.titleMedium?.copyWith(
                                            color: kDarkWhiteColor500,
                                          ),
                                        ),
                                        BlocBuilder<NewReservationCubit,
                                            NewReservationState>(
                                          buildWhen: (
                                            NewReservationState previous,
                                            NewReservationState current,
                                          ) =>
                                              previous.availableUsers !=
                                                  current.availableUsers ||
                                              previous.availableServices !=
                                                  current.availableServices,
                                          builder: (
                                            BuildContext context,
                                            NewReservationState state,
                                          ) =>
                                              ElevatedButton.icon(
                                            onPressed: () => isLoading
                                                ? null
                                                : SalonSetupHelper
                                                    .showNewSalonSetupSheet(
                                                    context,
                                                    availableServices:
                                                        state.availableServices,
                                                    availableUsers: <User>[],
                                                  ),
                                            icon: const Icon(
                                              Icons.content_cut_rounded,
                                            ),
                                            label: Text(
                                              LocaleKeys.add_services.tr(),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : selectedServices.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 20,
                                        ),
                                        child: Column(
                                          spacing: 20,
                                          children: <Widget>[
                                            Text(
                                              LocaleKeys.there_are_no_services
                                                  .tr(),
                                              softWrap: true,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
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
                                                        padding:
                                                            EdgeInsetsDirectional
                                                                .only(end: 8),
                                                        child: Icon(
                                                          Icons
                                                              .add_circle_outline,
                                                          color: kPrimaryColor,
                                                        ),
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: LocaleKeys
                                                          .add_services
                                                          .tr(),
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        color: kPrimaryColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : Column(
                                        children: <Widget>[
                                          ResponsiveGridList(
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
                                                    constraints:
                                                        const BoxConstraints(
                                                      maxWidth: 280,
                                                      minWidth: 120,
                                                    ),
                                                    child: getServiceCard(
                                                      context,
                                                      textTheme,
                                                      service,
                                                      currency,
                                                      state.requestStatus
                                                          .isLoading,
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                          ),

                                          // Total price
                                          Container(
                                            padding: const EdgeInsets.all(14),
                                            color: kPrimaryColor200,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: <Widget>[
                                                Text(
                                                  LocaleKeys.total.tr(),
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                MoneyText(
                                                  currency: currency,
                                                  value: selectedServices
                                                      .fold<double>(
                                                    0,
                                                    (
                                                      double sum,
                                                      AbstractService service,
                                                    ) =>
                                                        sum + service.price,
                                                  ),
                                                  valueStyle: textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),

        // Confirm button
        SafeArea(
          top: false,
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 14,
            ),
            child: BlocBuilder<NewReservationCubit, NewReservationState>(
              builder: (
                BuildContext context,
                NewReservationState state,
              ) =>
                  state.reservation?.paymentStatus == PaymentStatus.failed ||
                          state.reservation?.paymentStatus ==
                              PaymentStatus.pending
                      ? Row(
                          spacing: 16,
                          children: <Widget>[
                            // Create New Reservation Button
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => state.requestStatus.isLoading
                                    ? null
                                    : state.cashierMode
                                        ? context
                                            .read<NewReservationCubit>()
                                            .resetForm()
                                        : context.appRouter.maybePop(),
                                child: Text(
                                  LocaleKeys.create_new_appointment.tr(),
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
                                  if (state.requestStatus.isLoading) {
                                    return;
                                  }

                                  if (!isFunctionActionAccessible(context)) {
                                    return;
                                  }

                                  // Check if the client data is enabled and validate the form
                                  if (state.isClintDataEnabled) {
                                    if (!clientFormKey.currentState!
                                        .validate()) {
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
                      : IndicatorButton(
                          text: LocaleKeys.confirm.tr(),
                          isLoading: state.requestStatus.isLoading,
                          onLoadingText: isEdit
                              ? LocaleKeys.saving_changes.tr()
                              : LocaleKeys.confirming.tr(),
                          onPressed: () async {
                            if (state.requestStatus.isLoading) {
                              return;
                            }

                            if (!isFunctionActionAccessible(
                              context,
                            )) {
                              return;
                            }

                            if (!state.requestStatus.isLoading) {
                              // Check if the client data is enabled and validate the form
                              if (state.isClintDataEnabled) {
                                if (!clientFormKey.currentState!.validate()) {
                                  return;
                                }
                              }
                              onConfirmReservation(
                                context,
                                salonSettings,
                              );
                            }
                          },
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
            child: ServicesPickerWidget(
              currency: currency,
              pickServices: pickServices,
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
  ) =>
      CustomListTile(
        selectable: false,
        padding: EdgeInsets.zero,
        elevation: 0,
        leadingHeight: 80,
        trailingMargin: 0,
        imageWidget: CircleAvatar(
          radius: 24,
          backgroundColor: kWhiteColor200,
          backgroundImage: service.imgUrl != null
              ? CachedNetworkImageProvider(service.imgUrl ?? '')
              : kServicePlaceholder.image,
        ),
        title: Flexible(
          child: Align(
            alignment: Alignment.topLeft,
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                service is ServicesPackage
                    ? const Icon(
                        Icons.redeem_rounded,
                        color: kPrimaryColor,
                        size: 24,
                      )
                    : const Icon(
                        Icons.content_cut_rounded,
                        color: kBlueColor,
                        size: 24,
                      ),
                Flexible(
                  child: Text(
                    service.name,
                    textAlign: TextAlign.start,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    style: textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        subTitle1: MoneyText(
          currency: currency,
          value: service.price,
          valueStyle: textTheme.titleMedium?.copyWith(
            color: kDarkWhiteColor400,
            fontWeight: FontWeight.w400,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.remove_circle,
            color: kRedColor,
          ),
          onPressed: () => readOnly
              ? null
              : service is Service
                  ? context.read<NewReservationCubit>().onSelectService(service)
                  : service is ServicesPackage
                      ? context
                          .read<NewReservationCubit>()
                          .onSelectServicesPackage(service)
                      : null,
        ),
      );
}
