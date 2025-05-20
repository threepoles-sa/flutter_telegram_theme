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
  final Future<void> Function(BuildContext, SalonSettings) onConfirmReservation;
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
            padding: const EdgeInsets.only(bottom: 70),
            children: <Widget>[
              // Cashier mode
              if (!isEdit)
                BlocBuilder<NewReservationCubit, NewReservationState>(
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
                    child: Padding(
                      padding: kScaffoldPadding.copyWith(
                        bottom: 0,
                      ),
                      child: ListTile(
                        tileColor: kTransparent,
                        leading: Checkbox(
                          value: state.cashierMode,
                          onChanged: (bool? value) {
                            context.read<NewReservationCubit>().setCashierMode(
                                  value ?? false,
                                );
                          },
                        ),
                        title: Text(
                          LocaleKeys.cashier_mode.tr(),
                          style: context.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          LocaleKeys.cashier_mode_description.tr(),
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: kDarkWhiteColor400,
                          ),
                        ),
                        onTap: () =>
                            context.read<NewReservationCubit>().setCashierMode(
                                  !state.cashierMode,
                                ),
                      ),
                    ),
                  ),
                ),

              // Time picker & reservation status
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.fromLTRB(
                  14,
                  0,
                  14,
                  14,
                ),
                decoration: const BoxDecoration(
                  borderRadius: kDefaultRadius,
                  border: Border.fromBorderSide(
                    BorderSide(
                      color: kWhiteColor100,
                    ),
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    // Reservation status is done or not
                    Center(
                      child:
                          BlocBuilder<NewReservationCubit, NewReservationState>(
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
                          BlocBuilder<NewReservationCubit, NewReservationState>(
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
                                      color: kWhiteColor300,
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

              // Specialist picker if the user is admin or supervisor
              if (user.role.isNotSpecialist) ...<Widget>[
                // User title
                Padding(
                  padding: widgetPadding,
                  child: RichText(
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
                ),

                // User list
                SizedBox(
                  height: 110,
                  child: BlocBuilder<NewReservationCubit, NewReservationState>(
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
                        state.availableUsers.isEmpty
                            ? Center(
                                child: Text(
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
                              )
                            : ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                children: state.availableUsers
                                    .map(
                                      (User specialist) => SmallSpecialistCard(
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
              ],

              // Services picker
              if (!isTablet)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    24,
                    24,
                    0,
                  ),
                  child: BlocBuilder<NewReservationCubit, NewReservationState>(
                    buildWhen: (
                      NewReservationState previous,
                      NewReservationState current,
                    ) =>
                        previous.selectedServicesPackages !=
                            current.selectedServicesPackages ||
                        previous.selectedServices != current.selectedServices,
                    builder: (
                      BuildContext context,
                      NewReservationState state,
                    ) =>
                        GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => pickServices(
                        context: context,
                        state: state,
                        currency: currency,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          // Title & Selected services list
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                // Title
                                RichText(
                                  text: TextSpan(
                                    text: LocaleKeys.select_service_and_package
                                        .tr(),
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

                                // Selected services list
                                OverflowView.flexible(
                                  spacing: 6,
                                  direction: Axis.horizontal,
                                  children: <Widget>[
                                    for (ServicesPackage service
                                        in state.selectedServicesPackages)
                                      Container(
                                        padding: const EdgeInsets.all(
                                          4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: kWhiteColor100,
                                          borderRadius: BorderRadius.circular(
                                            50,
                                          ),
                                        ),
                                        child: Text(
                                          service.name,
                                          style: textTheme.bodyMedium!.copyWith(
                                            color: kGrayColor500,
                                          ),
                                        ),
                                      ),
                                    for (Service service
                                        in state.selectedServices)
                                      Container(
                                        padding: const EdgeInsets.all(
                                          4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: kWhiteColor100,
                                          borderRadius: BorderRadius.circular(
                                            50,
                                          ),
                                        ),
                                        child: Text(
                                          service.name,
                                          style: textTheme.bodyMedium!.copyWith(
                                            color: kGrayColor500,
                                          ),
                                        ),
                                      ),
                                  ],
                                  builder: (
                                    BuildContext context,
                                    int remainingItemCount,
                                  ) =>
                                      Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: kWhiteColor100,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: kCardBorderColor,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      '+$remainingItemCount',
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: kGrayColor500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Arrow icon
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: kBlackColor900,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Client
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ClientForm(
                  widgetPadding: widgetPadding,
                  clientFormKey: clientFormKey,
                  clientNameController: clientNameController,
                  clientPhoneController: clientPhoneController,
                  clientPhoneFocusNode: clientPhoneFocusNode,
                  // clientNameAutoCompleteKey:
                  //     clientNameAutoCompleteKey,
                  // clientPhoneAutoCompleteKey:
                  //     clientPhoneAutoCompleteKey,
                ),
              ),
            ],
          ),
        ),

        // Confirm button
        Padding(
          padding: const EdgeInsets.fromLTRB(
            14,
            8,
            14,
            20,
          ),
          child: BlocBuilder<NewReservationCubit, NewReservationState>(
            builder: (
              BuildContext context,
              NewReservationState state,
            ) =>
                IndicatorButton(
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
}
