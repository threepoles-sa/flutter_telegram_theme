import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flag/flag_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/form_validator.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/dummy_data.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/numerical_range_formatter.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';

@RoutePage()
class NewReservationView extends StatelessWidget {
  final String? reservationId;
  final Reservation? initReservation;
  final bool isEdit;

  /// On reservation created or updated.
  final void Function(Reservation)? onReservationCreated;

  const NewReservationView({
    super.key,
    @PathParam('id') this.reservationId,
    this.initReservation,
    this.onReservationCreated,
  }) : isEdit = initReservation != null || reservationId != null;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const EdgeInsetsGeometry widgetPadding =
        EdgeInsets.symmetric(vertical: 12, horizontal: 26);
    final StackRouter appRouter = context.appRouter;
    final Size size = context.mediaQuery.size;
    final TextEditingController dateFieldController = TextEditingController(
      text: (initReservation?.startTime ?? DateTime.now()).formatDate(),
    );
    final TextEditingController clientNameController = TextEditingController(
      text: initReservation?.client?.name,
    );
    final TextEditingController clientPhoneController = TextEditingController(
      // Without the country code '966'
      text: initReservation?.client?.phoneNumber?.substring(4),
    );

    final FocusNode clientPhoneFocusNode = FocusNode();
    final AppServices appServices = GetIt.I.get<AppServices>();
    final User user = appServices.user ?? kNullUser;
    final ApiBaseHelper apiBaseHelper = GetIt.I.get<ApiBaseHelper>();
    final bool isDemoMode = appServices.salon?.status.isDemo ?? false;

    bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
          action: FunctionAction.addReservation,
          showSheet: true,
          context: context,
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isEdit
                ? LocaleKeys.editing_reservation.tr()
                : LocaleKeys.adding_reservation.tr(),
          ),
          automaticallyImplyLeading: true,
        ),
        body: BlocProvider<NewReservationCubit>(
          create: (BuildContext context) {
            final NewReservationCubit cubit = NewReservationCubit(
              ReservationRepository(
                salonId: appServices.salon?.id,
                userId: appServices.user?.id,
                apiBaseHelper: apiBaseHelper,
              ),
              ServicesRepository(
                salonId: appServices.salon?.id,
                userId: appServices.user?.id,
                apiBaseHelper: apiBaseHelper,
              ),
              UserRepository(
                salonId: appServices.salon?.id,
                userId: appServices.user?.id,
                apiBaseHelper: apiBaseHelper,
              ),
              reservationId: reservationId,
              isDemoMode: isDemoMode,
              reservation: initReservation,
              client: initReservation?.client,
              availableServices: isDemoMode ? DummyData.services : <Service>[],
              availableServicesPackages:
                  isDemoMode ? DummyData.servicesPackages : <ServicesPackage>[],
              availableUsers:
                  isDemoMode ? DummyData.usersWithoutAdmin : <User>[],
            );
            cubit
                .insertSalonData(
                  currentSpecialistId: user.role.isSpecialist ? user.id : null,
                )
                .then(
                  (Either<String, Reservation?> value) => value.fold(
                      (String l) => CustomSnackBar.error(context, message: l),
                      (Reservation? r) {
                    if (r != null) {
                      // Set client data, if is it exist
                      dateFieldController.text = r.startTime.formatDate();
                      if (r.client != null) {
                        clientNameController.text = r.client?.name ?? '';
                        clientPhoneController.text =
                            r.client?.phoneNumber ?? '';
                      }
                    }
                  }),
                );
            return cubit;
          },
          child: BlocBuilder<NewReservationCubit, NewReservationState>(
            buildWhen:
                (NewReservationState previous, NewReservationState current) =>
                    previous.moduleStatus != current.moduleStatus,
            builder: (BuildContext context, NewReservationState state) => state
                    .moduleStatus.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Column(
                    children: <Widget>[
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.only(bottom: 70),
                          children: <Widget>[
                            // Time picker & reservation status
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 14,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        BlocBuilder<NewReservationCubit,
                                            NewReservationState>(
                                          builder: (
                                            BuildContext context,
                                            NewReservationState state,
                                          ) {
                                            final DateTime startDate =
                                                state.selectedTime;
                                            return BorderlessTextField(
                                              enabled: false,
                                              controller: dateFieldController,
                                              onTap: () async {
                                                final DateTime? pickedDate =
                                                    await DateTimeHelper
                                                        .datePicker(
                                                  context: context,
                                                  title: LocaleKeys
                                                      .reservation_date
                                                      .tr(),
                                                  initialDate: startDate,
                                                  maxDate: DateTime.now(),
                                                );
                                                dateFieldController.text =
                                                    pickedDate?.formatDate() ??
                                                        dateFieldController
                                                            .text;

                                                if (pickedDate != null &&
                                                    context.mounted) {
                                                  context
                                                      .read<
                                                          NewReservationCubit>()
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
                                                  text: LocaleKeys
                                                      .reservation_date
                                                      .tr(),
                                                  style: textTheme.titleSmall
                                                      ?.copyWith(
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
                                                      ? LocaleKeys
                                                          .add_purchase_date
                                                          .tr()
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
                                      cupertinoOverrideTheme:
                                          CupertinoThemeData(
                                        primaryColor: kPrimaryColor,
                                        brightness: Brightness.light,
                                        textTheme: CupertinoTextThemeData(
                                          textStyle:
                                              textTheme.titleLarge?.copyWith(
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
                                      delegates: const <LocalizationsDelegate<
                                          dynamic>>[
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
                                          child: BlocBuilder<
                                              NewReservationCubit,
                                              NewReservationState>(
                                            builder: (
                                              BuildContext context,
                                              NewReservationState state,
                                            ) =>
                                                NotificationListener<
                                                    ScrollNotification>(
                                              child: CupertinoDatePicker(
                                                initialDateTime:
                                                    state.selectedTime,
                                                use24hFormat: false,
                                                mode: CupertinoDatePickerMode
                                                    .time,
                                                onDateTimeChanged: (DateTime
                                                        dateTime) =>
                                                    context
                                                        .read<
                                                            NewReservationCubit>()
                                                        .updateSelectedTime(
                                                          dateTime,
                                                        ),
                                              ),
                                              onNotification:
                                                  (ScrollNotification value) {
                                                value is ScrollUpdateNotification ||
                                                        value
                                                            is ScrollStartNotification ||
                                                        value
                                                            is OverscrollNotification
                                                    ? context
                                                        .read<
                                                            NewReservationCubit>()
                                                        .onTimeChange()
                                                    : context
                                                        .read<
                                                            NewReservationCubit>()
                                                        .validateForm(null);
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
                                child: BlocBuilder<NewReservationCubit,
                                    NewReservationState>(
                                  buildWhen: (
                                    NewReservationState previous,
                                    NewReservationState current,
                                  ) =>
                                      previous.availableUsers !=
                                          current.availableUsers ||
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
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kGrayColor500,
                                                ),
                                              ),
                                            )
                                          : ListView(
                                              scrollDirection: Axis.horizontal,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 18,
                                              ),
                                              children: state.availableUsers
                                                  .map(
                                                    (User specialist) =>
                                                        SmallSpecialistCard(
                                                      specialist: specialist,
                                                      isSelected: state
                                                              .selectedSpecialistId ==
                                                          specialist.id,
                                                      onTap: () => context
                                                          .read<
                                                              NewReservationCubit>()
                                                          .onSelectSpecialist(
                                                            specialist.id ??
                                                                '0',
                                                          ),
                                                    ),
                                                  )
                                                  .toList(),
                                            ),
                                ),
                              ),
                            ],

                            // Services picker
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(24, 24, 24, 16),
                              child: BlocBuilder<NewReservationCubit,
                                  NewReservationState>(
                                buildWhen: (
                                  NewReservationState previous,
                                  NewReservationState current,
                                ) =>
                                    previous.selectedServicesPackages !=
                                        current.selectedServicesPackages ||
                                    previous.selectedServices !=
                                        current.selectedServices,
                                builder: (
                                  BuildContext context,
                                  NewReservationState state,
                                ) =>
                                    GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () async {
                                    String searchQuery = '';
                                    final List<Service> selectedService =
                                        state.selectedServices.toList();
                                    final List<ServicesPackage>
                                        selectedServicesPackages =
                                        state.selectedServicesPackages.toList();
                                    final List<Service> availableServices =
                                        state.availableServices;
                                    final List<ServicesPackage>
                                        availableServicesPackages =
                                        state.availableServicesPackages;

                                    final PageController pageController =
                                        PageController();
                                    int pageIndex = 0;

                                    await CustomBottomSheet.show(
                                      context,
                                      height: size.height * 0.8,
                                      title: LocaleKeys
                                          .select_service_and_package
                                          .tr(),
                                      widget: (BuildContext sheetContext) =>
                                          StatefulBuilder(
                                        builder:
                                            (BuildContext context, setter) {
                                          final List<Service> foundedServices =
                                              availableServices
                                                  .search(searchQuery);
                                          final List<ServicesPackage>
                                              foundedServicesPackages =
                                              availableServicesPackages
                                                  .search(searchQuery);

                                          return Column(
                                            children: <Widget>[
                                              // Services & packages toggle buttons
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 12.0,
                                                ),
                                                child: LayoutBuilder(
                                                  builder: (
                                                    BuildContext context,
                                                    BoxConstraints constraints,
                                                  ) =>
                                                      ToggleButtons(
                                                    isSelected: <bool>[
                                                      pageIndex == 0,
                                                      pageIndex == 1,
                                                    ],
                                                    constraints:
                                                        BoxConstraints.expand(
                                                      width:
                                                          constraints.maxWidth *
                                                              0.45,
                                                    ),
                                                    onPressed: (
                                                      int selected,
                                                    ) {
                                                      pageIndex = selected;
                                                      searchQuery =
                                                          selected == 0
                                                              ? ''
                                                              : searchQuery;
                                                      pageController
                                                          .animateToPage(
                                                        selected,
                                                        duration:
                                                            kThemeAnimationDuration,
                                                        curve: Curves.easeInOut,
                                                      );
                                                    },
                                                    children: <Widget>[
                                                      ToggleOption(
                                                        isSelected:
                                                            pageIndex == 0,
                                                        title: LocaleKeys
                                                            .services
                                                            .tr(),
                                                      ),
                                                      ToggleOption(
                                                        isSelected:
                                                            pageIndex == 1,
                                                        title: LocaleKeys
                                                            .services_packages
                                                            .tr(),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),

                                              // Search bar
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 18.0,
                                                ),
                                                child: BorderlessTextField(
                                                  labelWidget: Text(
                                                    LocaleKeys
                                                        .search_by_service_or_package_name
                                                        .tr(),
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor400,
                                                      fontSize: 17,
                                                    ),
                                                  ),
                                                  onChanged: (String value) =>
                                                      setter(
                                                    () => searchQuery = value,
                                                  ),
                                                  suffixWidget: const Icon(
                                                    Icons.search,
                                                    color: kBlackColor,
                                                  ),
                                                ),
                                              ),

                                              // Services & packages list
                                              Expanded(
                                                child: Material(
                                                  elevation: 0,
                                                  child: PageView(
                                                    controller: pageController,
                                                    onPageChanged: (int page) {
                                                      setter(
                                                        () {
                                                          pageIndex = page;
                                                          searchQuery =
                                                              page == 0
                                                                  ? ''
                                                                  : searchQuery;
                                                        },
                                                      );
                                                    },
                                                    children: <Widget>[
                                                      // Services
                                                      ListView(
                                                        children: <Widget>[
                                                          for (Service service
                                                              in foundedServices)
                                                            ServiceListTile(
                                                              service: service,
                                                              isSelected:
                                                                  selectedService
                                                                      .contains(
                                                                service,
                                                              ),
                                                              onTap: () =>
                                                                  setter(
                                                                () => selectedService
                                                                    .onSelect(
                                                                  service,
                                                                ),
                                                              ),
                                                            ),
                                                        ],
                                                      ),

                                                      // Services packages
                                                      ListView(
                                                        children: <Widget>[
                                                          for (ServicesPackage servicePackage
                                                              in foundedServicesPackages)
                                                            ServiceListTile(
                                                              service:
                                                                  servicePackage,
                                                              isSelected:
                                                                  selectedServicesPackages
                                                                      .contains(
                                                                servicePackage,
                                                              ),
                                                              onTap: () =>
                                                                  setter(
                                                                () => selectedServicesPackages
                                                                    .onSelect(
                                                                  servicePackage,
                                                                ),
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),

                                              // Confirm button
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 18.0,
                                                ),
                                                child: ElevatedButton(
                                                  child: Text(
                                                    LocaleKeys.save_options
                                                        .tr(),
                                                  ),
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          context, <String,
                                                              List<Object>>{
                                                    'selectedServices':
                                                        selectedService,
                                                    'selectedServicesPackages':
                                                        selectedServicesPackages,
                                                  }),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ).then((value) {
                                      final Map<String, List<Object>>? data =
                                          value;

                                      if (data != null) {
                                        context
                                            .read<NewReservationCubit>()
                                            .updateSelectedServices(
                                              data['selectedServices']
                                                  as List<Service>,
                                            );
                                        context
                                            .read<NewReservationCubit>()
                                            .updateSelectedServicesPackages(
                                              data['selectedServicesPackages']
                                                  as List<ServicesPackage>,
                                            );
                                      }
                                    });
                                  },
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      // Title & Selected services list
                                      Flexible(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            // Title
                                            RichText(
                                              text: TextSpan(
                                                text: LocaleKeys
                                                    .select_service_and_package
                                                    .tr(),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kBlackColor,
                                                ),
                                                children: <InlineSpan>[
                                                  TextSpan(
                                                    text: ' *',
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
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
                                                    in state
                                                        .selectedServicesPackages)
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                      4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: kWhiteColor100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        50,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      service.name,
                                                      style: textTheme
                                                          .bodyMedium!
                                                          .copyWith(
                                                        color: kGrayColor500,
                                                      ),
                                                    ),
                                                  ),
                                                for (Service service
                                                    in state.selectedServices)
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                      4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: kWhiteColor100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        50,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      service.name,
                                                      style: textTheme
                                                          .bodyMedium!
                                                          .copyWith(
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
                                                padding:
                                                    const EdgeInsets.all(4),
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
                                                  style: textTheme.bodyMedium!
                                                      .copyWith(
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
                                        color: kDarkWhiteColor400,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Client
                            Padding(
                              padding: widgetPadding,
                              child: BlocBuilder<NewReservationCubit,
                                  NewReservationState>(
                                buildWhen: (
                                  NewReservationState previous,
                                  NewReservationState current,
                                ) =>
                                    previous.client != current.client ||
                                    previous.isClintDataEnabled !=
                                        current.isClintDataEnabled,
                                builder: (
                                  BuildContext context,
                                  NewReservationState state,
                                ) =>
                                    Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => context
                                          .read<NewReservationCubit>()
                                          .updateClintAvailability(),
                                      child: Row(
                                        // CheckBox
                                        children: <Widget>[
                                          Checkbox(
                                            value: state.isClintDataEnabled,
                                            onChanged: (bool? value) => context
                                                .read<NewReservationCubit>()
                                                .updateClintAvailability(),
                                          ),

                                          // Title
                                          Text(
                                            LocaleKeys.customer_information
                                                .tr(),
                                            style: textTheme.titleMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (state.isClintDataEnabled) ...<Widget>[
                                      // Client name
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 12.0),
                                        child: BorderlessTextField(
                                          controller: clientNameController,
                                          textInputAction: TextInputAction.next,
                                          onEditingComplete: () =>
                                              clientPhoneFocusNode
                                                  .requestFocus(),
                                          onChanged: (String value) => context
                                              .read<NewReservationCubit>()
                                              .updateClient(
                                                state.client?.copyWith(
                                                      name: value,
                                                    ) ??
                                                    Client(
                                                      name: value,
                                                      phoneNumber:
                                                          clientPhoneController
                                                              .text,
                                                    ),
                                              ),
                                          labelWidget: RichText(
                                            text: TextSpan(
                                              text: LocaleKeys.client_name.tr(),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor400,
                                              ),
                                            ),
                                          ),
                                          suffixWidget: state.client?.name
                                                      ?.isNotEmpty ??
                                                  false
                                              ? GestureDetector(
                                                  onTap: () {
                                                    clientNameController
                                                        .clear();
                                                    context
                                                        .read<
                                                            NewReservationCubit>()
                                                        .updateClient(
                                                          state.client
                                                                  ?.copyWith(
                                                                name: '',
                                                              ) ??
                                                              Client(
                                                                name: '',
                                                                phoneNumber:
                                                                    clientPhoneController
                                                                        .text,
                                                              ),
                                                        );
                                                  },
                                                  child: const ClearWidget(),
                                                )
                                              : kEmptyIcon,
                                        ),
                                      ),

                                      // Phone number
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 16.0),
                                        child: Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: BorderlessTextField(
                                            controller: clientPhoneController,
                                            focusNode: clientPhoneFocusNode,
                                            textInputAction:
                                                TextInputAction.done,
                                            keyboardType: TextInputType.phone,
                                            maxLength: 9,
                                            inputFormatters:
                                                kPhoneNumberFormatter,
                                            onChanged: (String value) => context
                                                .read<NewReservationCubit>()
                                                .updateClient(
                                                  state.client?.copyWith(
                                                        phoneNumber:
                                                            '+966$value',
                                                      ) ??
                                                      Client(
                                                        name:
                                                            clientNameController
                                                                .text,
                                                        phoneNumber:
                                                            '+966$value',
                                                      ),
                                                ),
                                            labelWidget: RichText(
                                              text: TextSpan(
                                                text: LocaleKeys.phone_number
                                                    .tr(),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor400,
                                                ),
                                                children: <InlineSpan>[
                                                  TextSpan(
                                                    text: ' *',
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kRedColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            suffixWidget: state
                                                        .client
                                                        ?.phoneNumber
                                                        ?.isNotEmpty ??
                                                    false
                                                ? GestureDetector(
                                                    onTap: () {
                                                      clientPhoneController
                                                          .clear();
                                                      context
                                                          .read<
                                                              NewReservationCubit>()
                                                          .updateClient(
                                                            state.client
                                                                    ?.copyWith(
                                                                  phoneNumber:
                                                                      '',
                                                                ) ??
                                                                Client(
                                                                  name:
                                                                      clientNameController
                                                                          .text,
                                                                  phoneNumber:
                                                                      '',
                                                                ),
                                                          );
                                                    },
                                                    child: const ClearWidget(),
                                                  )
                                                : kEmptyIcon,
                                            prefixWidget: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                0,
                                                8,
                                                8,
                                                8,
                                              ),
                                              child: IntrinsicHeight(
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    const Padding(
                                                      padding: EdgeInsets.only(
                                                        left: 6.0,
                                                      ),
                                                      child: Flag.fromString(
                                                        'SA',
                                                        height: 16,
                                                        width: 24,
                                                        fit: BoxFit.fill,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8.0,
                                                      ),
                                                      child: Text(
                                                        '+966',
                                                        style: textTheme
                                                            .labelLarge
                                                            ?.copyWith(
                                                          color: kBlackColor,
                                                        ),
                                                      ),
                                                    ),
                                                    const VerticalDivider(
                                                      width: 3,
                                                      endIndent: 0,
                                                      indent: 8,
                                                      color: kBlackColor,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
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
                        child: BlocBuilder<NewReservationCubit,
                            NewReservationState>(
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
                              if (!isFunctionActionAccessible()) {
                                return;
                              }

                              // Validate the form
                              if (state.selectedSpecialistId == null ||
                                  (!(appServices.salonSettings
                                              ?.enableBookWithoutService ??
                                          false) &&
                                      state.selectedServices.isEmpty &&
                                      state.selectedServicesPackages.isEmpty) ||
                                  (state.isClintDataEnabled &&
                                      clientPhoneController.text.isEmpty)) {
                                return context.showWarningSnackBar(
                                  message:
                                      LocaleKeys.please_fill_out_the_form.tr(),
                                );
                              }

                              final double totalPrice = state
                                      .selectedServices.getTotalPrice +
                                  state.selectedServicesPackages.getTotalPrice;
                              final Reservation newReservation = state
                                          .reservation !=
                                      null
                                  ? state.reservation!.copyWith(
                                      specialistId: state.selectedSpecialistId,
                                      startTime: state.selectedTime,
                                      finishTime: state.selectedTime.add(
                                        const Duration(minutes: 10),
                                      ),
                                      actualPrice: totalPrice,
                                      status: state.isDone
                                          ? ElementStatus.completed
                                          : ElementStatus.active,
                                      services: state.selectedServices,
                                      servicesPackage:
                                          state.selectedServicesPackages,
                                    )
                                  : Reservation(
                                      id: '0',
                                      createdBy: appServices.user?.id ?? '0',
                                      specialistId:
                                          state.selectedSpecialistId ?? '0',
                                      closingCause: '',
                                      totalPriceCredit: 0,
                                      totalPriceCash: 0,
                                      totalPrice: 0,
                                      actualPrice: totalPrice,
                                      discount: 0,
                                      totalTax: totalPrice * 0.15,
                                      tax: 0.15,
                                      startTime: state.selectedTime,
                                      finishTime: state.selectedTime.add(
                                        const Duration(minutes: 10),
                                      ),
                                      status: state.isDone
                                          ? ElementStatus.completed
                                          : ElementStatus.active,
                                      services: state.selectedServices,
                                      servicesPackage:
                                          state.selectedServicesPackages,
                                      timeCreated: DateTime.now(),
                                      paymentMethod: PaymentMethod.credit,
                                    );

                              if (!state.requestStatus.isLoading) {
                                // Show payment sheet only if the reservation is accepted and not active(Is done).
                                if (state.isDone) {
                                  final double totalServicesPrice =
                                      state.selectedServices.getTotalPrice;
                                  final double totalServicesPackagePrice = state
                                      .selectedServicesPackages.getTotalPrice;
                                  final double actualPrice =
                                      totalServicesPrice +
                                          totalServicesPackagePrice;
                                  PaymentMethod selectedPaymentMethod =
                                      PaymentMethod.credit;
                                  final TextEditingController cashController =
                                      TextEditingController();
                                  final TextEditingController creditController =
                                      TextEditingController(
                                    text: actualPrice.toString(),
                                  );
                                  final FocusNode creditFocusNode = FocusNode();
                                  final GlobalKey<FormState> formKey =
                                      GlobalKey<FormState>();
                                  double cash = 0;
                                  double credit = actualPrice;
                                  bool isSubmitReady = false;

                                  void changePaymentMethod(
                                    PaymentMethod paymentMethod,
                                  ) {
                                    // Reset all data
                                    cashController.clear();
                                    creditController.clear();
                                    cash = 0;
                                    credit = 0;

                                    selectedPaymentMethod = paymentMethod;
                                  }

                                  await CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.payment_method.tr(),
                                    height: 500,
                                    widget: (BuildContext sheetContext) =>
                                        StatefulBuilder(
                                      builder: (
                                        BuildContext context,
                                        setState,
                                      ) =>
                                          Column(
                                        children: <Widget>[
                                          // Payment methods
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 30.0,
                                              bottom: 8,
                                            ),
                                            child: SizedBox(
                                              height: 54,
                                              child: ListView(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                children:
                                                    PaymentMethod.values.map((
                                                  PaymentMethod paymentMethod,
                                                ) {
                                                  final bool isSelected =
                                                      selectedPaymentMethod ==
                                                          paymentMethod;

                                                  return GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () => setState(
                                                      () => changePaymentMethod(
                                                        paymentMethod,
                                                      ),
                                                    ),
                                                    child: Container(
                                                      margin:
                                                          const EdgeInsetsDirectional
                                                              .only(
                                                        bottom: 12.0,
                                                        end: 8,
                                                      ),
                                                      decoration:
                                                          kContainerDecoration
                                                              .copyWith(
                                                        color: isSelected
                                                            ? kPrimaryColor100
                                                            : kWhiteColor,
                                                        border: Border.all(
                                                          color: isSelected
                                                              ? kPrimaryColor
                                                              : kWhiteColor200,
                                                        ),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: <Widget>[
                                                          // CheckBox widget
                                                          OutlineRadioButton<
                                                              PaymentMethod>(
                                                            value:
                                                                paymentMethod,
                                                            groupValue:
                                                                selectedPaymentMethod,
                                                            onChanged: (
                                                              PaymentMethod?
                                                                  paymentMethod,
                                                            ) =>
                                                                paymentMethod ==
                                                                        null
                                                                    ? null
                                                                    : setState(
                                                                        () {
                                                                        changePaymentMethod(
                                                                          paymentMethod,
                                                                        );
                                                                      }),
                                                          ),

                                                          Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .only(
                                                              end: 8.0,
                                                            ),
                                                            child: Text(
                                                              paymentMethod.name
                                                                  .tr(),
                                                              style: textTheme
                                                                  .titleMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kDarkWhiteColor500,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ),

                                          // Financial details
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16.0,
                                            ),
                                            child: InfoCard(
                                              bodyPadding: EdgeInsets.zero,
                                              title: Text(
                                                LocaleKeys.details.tr(),
                                              ),
                                              body: Column(
                                                children: <Widget>[
                                                  SimpleTableRow(
                                                    title: LocaleKeys.discount
                                                        .tr(),
                                                    value:
                                                        '${actualPrice - (cash + credit == 0 ? actualPrice : (cash + credit))} ${LocaleKeys.sar.tr()}',
                                                  ),

                                                  // Total amount
                                                  SimpleTableRow(
                                                    title: LocaleKeys
                                                        .actual_price
                                                        .tr(),
                                                    value:
                                                        '$actualPrice ${LocaleKeys.sar.tr()}',
                                                    isDark: true,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                          // Total cost editing
                                          Form(
                                            key: formKey,
                                            child: selectedPaymentMethod
                                                    .isCashAndCredit
                                                ? Row(
                                                    children: <Widget>[
                                                      // Cash
                                                      Expanded(
                                                        flex: 1,
                                                        child:
                                                            BorderlessTextField(
                                                          controller:
                                                              cashController,
                                                          labelWidget: RichText(
                                                            text: TextSpan(
                                                              children: <InlineSpan>[
                                                                TextSpan(
                                                                  text:
                                                                      LocaleKeys
                                                                          .cash
                                                                          .tr(),
                                                                  style: textTheme
                                                                      .titleMedium
                                                                      ?.copyWith(
                                                                    color:
                                                                        kDarkWhiteColor500,
                                                                  ),
                                                                ),
                                                                kMandatoryField,
                                                              ],
                                                            ),
                                                          ),
                                                          suffixWidget: Text(
                                                            LocaleKeys.sar.tr(),
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                          ),
                                                          keyboardType:
                                                              const TextInputType
                                                                  .numberWithOptions(
                                                            decimal: true,
                                                          ),
                                                          textInputAction:
                                                              TextInputAction
                                                                  .next,
                                                          onEditingComplete:
                                                              () {
                                                            creditFocusNode
                                                                .requestFocus();
                                                          },
                                                          onChanged: (
                                                            String value,
                                                          ) {
                                                            final double
                                                                cashValue =
                                                                double.tryParse(
                                                                      value,
                                                                    ) ??
                                                                    0;

                                                            setState(
                                                              () {
                                                                cash =
                                                                    cashValue;
                                                              },
                                                            );
                                                          },
                                                          inputFormatters: <TextInputFormatter>[
                                                            PriceInputFormatter(),
                                                            NumericalRangeFormatter(
                                                              min: 0,
                                                              max: actualPrice -
                                                                  credit,
                                                            ),
                                                          ],
                                                          validator: (
                                                            String? value,
                                                          ) =>
                                                              FormValidator
                                                                  .required(
                                                            value,
                                                            LocaleKeys
                                                                .enter_total_cash_cost
                                                                .tr(),
                                                          ),
                                                        ),
                                                      ),
                                                      kHorizontalSpace,

                                                      // Credit
                                                      Expanded(
                                                        flex: 1,
                                                        child:
                                                            BorderlessTextField(
                                                          focusNode:
                                                              creditFocusNode,
                                                          controller:
                                                              creditController,
                                                          labelWidget: RichText(
                                                            text: TextSpan(
                                                              children: <InlineSpan>[
                                                                TextSpan(
                                                                  text:
                                                                      LocaleKeys
                                                                          .credit
                                                                          .tr(),
                                                                  style: textTheme
                                                                      .titleMedium
                                                                      ?.copyWith(
                                                                    color:
                                                                        kDarkWhiteColor500,
                                                                  ),
                                                                ),
                                                                kMandatoryField,
                                                              ],
                                                            ),
                                                          ),
                                                          suffixWidget: Text(
                                                            LocaleKeys.sar.tr(),
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                          ),
                                                          keyboardType:
                                                              const TextInputType
                                                                  .numberWithOptions(
                                                            decimal: true,
                                                          ),
                                                          onChanged: (
                                                            String value,
                                                          ) {
                                                            final double
                                                                creditValue =
                                                                double.tryParse(
                                                                      value,
                                                                    ) ??
                                                                    0;

                                                            setState(
                                                              () {
                                                                credit =
                                                                    creditValue;
                                                              },
                                                            );
                                                          },
                                                          inputFormatters: <TextInputFormatter>[
                                                            PriceInputFormatter(),
                                                            NumericalRangeFormatter(
                                                              min: 0,
                                                              max: actualPrice -
                                                                  cash,
                                                            ),
                                                          ],
                                                          validator: (
                                                            String? value,
                                                          ) =>
                                                              FormValidator
                                                                  .required(
                                                            value,
                                                            LocaleKeys
                                                                .enter_total_credit_cost
                                                                .tr(),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : BorderlessTextField(
                                                    controller:
                                                        creditController,
                                                    labelWidget: RichText(
                                                      text: TextSpan(
                                                        children: <InlineSpan>[
                                                          TextSpan(
                                                            text: LocaleKeys
                                                                .amount_paid
                                                                .tr(),
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                          ),
                                                          kMandatoryField,
                                                        ],
                                                      ),
                                                    ),
                                                    onChanged: (String value) {
                                                      final double priceValue =
                                                          double.tryParse(
                                                                value,
                                                              ) ??
                                                              0;

                                                      setState(
                                                        () {
                                                          selectedPaymentMethod
                                                                  .isCash
                                                              ? cash =
                                                                  priceValue
                                                              : credit =
                                                                  priceValue;
                                                        },
                                                      );
                                                    },
                                                    keyboardType:
                                                        const TextInputType
                                                            .numberWithOptions(
                                                      decimal: true,
                                                    ),
                                                    suffixWidget: Text(
                                                      LocaleKeys.sar.tr(),
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor500,
                                                      ),
                                                    ),
                                                    inputFormatters: <TextInputFormatter>[
                                                      PriceInputFormatter(),
                                                      NumericalRangeFormatter(
                                                        min: 0,
                                                        max: actualPrice,
                                                      ),
                                                    ],
                                                    validator: (
                                                      String? value,
                                                    ) =>
                                                        FormValidator.required(
                                                      value,
                                                      selectedPaymentMethod
                                                              .isCash
                                                          ? LocaleKeys
                                                              .enter_total_cash_cost
                                                              .tr()
                                                          : LocaleKeys
                                                              .enter_total_credit_cost
                                                              .tr(),
                                                    ),
                                                  ),
                                          ),
                                          const Spacer(),

                                          // Confirm button
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16.0,
                                            ),
                                            child: ElevatedButton(
                                              onPressed: () {
                                                if (formKey.currentState!
                                                    .validate()) {
                                                  isSubmitReady = true;
                                                  Navigator.pop(context);
                                                }
                                              },
                                              child: Text(
                                                LocaleKeys.confirm.tr(),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ).then(
                                    (value) {
                                      final double totalPaid = cash + credit;
                                      isSubmitReady
                                          ? isEdit
                                              ? context
                                                  .read<NewReservationCubit>()
                                                  .updateReservation(
                                                    newReservation.copyWith(
                                                      paymentMethod:
                                                          selectedPaymentMethod,
                                                      totalPriceCash: cash,
                                                      totalPriceCredit: credit,
                                                      totalPrice: totalPaid,
                                                      actualPrice: actualPrice,
                                                      discount: actualPrice -
                                                          (cash + credit),
                                                    ),
                                                  )
                                                  .then(
                                                  (
                                                    Either<String, Reservation>
                                                        value,
                                                  ) {
                                                    value.fold(
                                                        (String message) =>
                                                            context
                                                                .showErrorSnackBar(
                                                              message: message,
                                                            ), (
                                                      Reservation
                                                          updatedReservation,
                                                    ) {
                                                      context
                                                          .showSuccessSnackBar(
                                                        message: updatedReservation
                                                                .status
                                                                .isCompleted
                                                            ? LocaleKeys
                                                                .reservation_confirmed
                                                                .tr()
                                                            : LocaleKeys
                                                                .reservation_updated
                                                                .tr(),
                                                      );
                                                      onReservationCreated
                                                          ?.call(
                                                        updatedReservation,
                                                      );
                                                      appRouter.maybePop();
                                                    });
                                                  },
                                                )
                                              : context
                                                  .read<NewReservationCubit>()
                                                  .createReservation(
                                                    newReservation.copyWith(
                                                      paymentMethod:
                                                          selectedPaymentMethod,
                                                      totalPriceCash: cash,
                                                      totalPriceCredit: credit,
                                                      totalPrice: totalPaid,
                                                      actualPrice: actualPrice,
                                                      discount: actualPrice -
                                                          (cash + credit),
                                                    ),
                                                  )
                                                  .then((
                                                  Either<String, Reservation>
                                                      value,
                                                ) {
                                                  value.fold(
                                                      (String message) =>
                                                          context
                                                              .showErrorSnackBar(
                                                            message: message,
                                                          ), (
                                                    Reservation reservation,
                                                  ) {
                                                    context.showSuccessSnackBar(
                                                      message: reservation
                                                              .status
                                                              .isCompleted
                                                          ? LocaleKeys
                                                              .reservation_confirmed
                                                              .tr()
                                                          : LocaleKeys
                                                              .reservation_updated
                                                              .tr(),
                                                    );
                                                    onReservationCreated?.call(
                                                      reservation,
                                                    );
                                                    appRouter.maybePop();
                                                  });
                                                })
                                          : null;
                                    },
                                  );
                                } else {
                                  isEdit
                                      ? context
                                          .read<NewReservationCubit>()
                                          .updateReservation(newReservation)
                                          .then(
                                          (
                                            Either<String, Reservation> value,
                                          ) {
                                            value.fold(
                                                (String message) =>
                                                    context.showErrorSnackBar(
                                                      message: message,
                                                    ), (
                                              Reservation updatedReservation,
                                            ) {
                                              context.showSuccessSnackBar(
                                                message: updatedReservation
                                                        .status.isCompleted
                                                    ? LocaleKeys
                                                        .reservation_confirmed
                                                        .tr()
                                                    : LocaleKeys
                                                        .reservation_updated
                                                        .tr(),
                                              );
                                              onReservationCreated
                                                  ?.call(updatedReservation);
                                              appRouter.maybePop();
                                            });
                                          },
                                        )
                                      : context
                                          .read<NewReservationCubit>()
                                          .createReservation(newReservation)
                                          .then(
                                            (
                                              Either<String, Reservation> value,
                                            ) =>
                                                value.fold(
                                                    (String message) => context
                                                            .showErrorSnackBar(
                                                          message: message,
                                                        ),
                                                    (Reservation reservation) {
                                              context.showSuccessSnackBar(
                                                message: reservation
                                                        .status.isCompleted
                                                    ? LocaleKeys
                                                        .reservation_confirmed
                                                        .tr()
                                                    : LocaleKeys
                                                        .reservation_updated
                                                        .tr(),
                                              );
                                              onReservationCreated
                                                  ?.call(reservation);
                                              appRouter.maybePop();
                                            }),
                                          );
                                }
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
