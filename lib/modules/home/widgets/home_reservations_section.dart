import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/modules/new_reservation/widgets/quick_time_picker.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/salon_timezone_notice.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

class HomeReservationsSection extends StatelessWidget {
  const HomeReservationsSection({super.key});

  Future<void> _showQuickBookingSheet(BuildContext context) async {
    final HomeState homeState = context.read<HomeCubit>().state;
    final List<User> specialists = homeState.specialists;
    final String dateFormat = context
        .read<UserSettingsCubit>()
        .state
        .userPreferences
        .dateFormat;

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.home_quick_booking.tr(),
      height: 770,
      isScrollControlled: true,
      bodyPadding: const EdgeInsets.all(12),
      widget: (BuildContext sheetContext) => MultiBlocProvider(
        providers: [
          BlocProvider<HomeCubit>.value(value: context.read<HomeCubit>()),
          BlocProvider<UserSettingsCubit>.value(
            value: context.read<UserSettingsCubit>(),
          ),
        ],
        child: _QuickBookingSheet(
          specialists: specialists,
          dateFormat: dateFormat,
          homeState: homeState,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            spacing: 12,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Image
              SvgPicture.asset(AppStrings.calenderImage, width: 68),

              // Title and Subtitle
              Column(
                spacing: 6,
                children: <Widget>[
                  HomeSectionHeader(title: LocaleKeys.reservations.tr()),
                  Text(
                    LocaleKeys.home_add_reservation_now.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),

              // Spacer
              const Gap(68),
            ],
          ),

          Row(
            spacing: 12,
            children: <Widget>[
              Expanded(
                child: _ActionButton(
                  label: LocaleKeys.home_quick_booking.tr(),
                  onPressed: () => _showQuickBookingSheet(context),
                ),
              ),

              Expanded(
                child: _ActionButton(
                  label: LocaleKeys.add_reservation.tr(),
                  isPrimary: false,
                  onPressed: () =>
                      context.appRouter.navigate(NewReservationRoute()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickBookingSheet extends StatefulWidget {
  final List<User> specialists;
  final String dateFormat;
  final HomeState homeState;

  const _QuickBookingSheet({
    required this.specialists,
    required this.dateFormat,
    required this.homeState,
  });

  @override
  State<_QuickBookingSheet> createState() => _QuickBookingSheetState();
}

class _QuickBookingSheetState extends State<_QuickBookingSheet> {
  late String? selectedSpecialistId;
  late DateTime selectedDateTime;
  late bool isQuickTimeMode;
  late final TextEditingController dateFieldController;
  bool _isCreating = false; // loading indicator for create action

  @override
  void initState() {
    super.initState();
    selectedSpecialistId = widget.specialists.isNotEmpty
        ? widget.specialists.first.id
        : null;
    selectedDateTime = DateTime.now();
    isQuickTimeMode = true;
    dateFieldController = TextEditingController(
      text: selectedDateTime.formatDate(dateFormat: widget.dateFormat),
    );
  }

  @override
  void dispose() {
    dateFieldController.dispose();
    super.dispose();
  }

  Future<void> _createReservation(
    BuildContext ctx,
    Reservation initReservation,
  ) async {
    setState(() => _isCreating = true);

    final ReservationRepository repo = ReservationRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: GetIt.I<AppServices>().salon?.id ?? '',
      userId: GetIt.I<AppServices>().user?.id ?? '',
    );

    await repo
        .createReservation(reservation: initReservation)
        .then(
          (value) => value.fold(
            (ApiException l) {
              if (GetIt.I.isRegistered<EventSender>()) {
                GetIt.I<EventSender>().addEvent(
                  AnalyticsEvent(
                    ShareekEventTags.instance.quickScheduleNewAppointmentFailure,
                    properties: <String, dynamic>{
                      'failure_reason': l.message,
                      'response_code': l.statusCode?.toString() ?? '',
                    },
                  ),
                );
              }
              setState(() => _isCreating = false);
              ctx.showErrorSnackBar(message: l.message);
            },
            (tuple) {
              final Reservation r = tuple.value1;
              if (GetIt.I.isRegistered<EventSender>()) {
                GetIt.I<EventSender>().addEvent(
                  AnalyticsEvent(
                    ShareekEventTags.instance.quickScheduleNewAppointmentSuccessfull,
                  ),
                );
              }
              setState(() => _isCreating = false);
              Navigator.of(ctx).pop();
              ctx.showSuccessSnackBar(
                message: r.status.isActive
                    ? LocaleKeys.reservation_added.tr()
                    : LocaleKeys.reservation_confirmed.tr(),
              );

              // Refresh Home upcoming appointments
              ctx.read<HomeCubit>().loadUpcomingAppointments();


              if (GetIt.I.isRegistered<RefreshManager>()) {
                GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                  StaleKey.reservationManagement,
                  StaleKey.home,
                ]);
              }
            },
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final HomeState homeState = widget.homeState;
    final List<User> specialists = widget.specialists;
    final String dateFormat = widget.dateFormat;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          LocaleKeys.specialists.tr(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (specialists.isEmpty)
          Text(
            LocaleKeys.you_dont_have_specialists_in_your_salon.tr(),
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: specialists.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int index) {
                final User specialist = specialists[index];
                final bool isSelected = selectedSpecialistId == specialist.id;

                return SizedBox(
                  width: 130,
                  child: SmallSpecialistCard(
                    specialist: specialist,
                    margin: EdgeInsets.zero,
                    isSelected: isSelected,
                    onTap: () => setState(() {
                      selectedSpecialistId = specialist.id;
                    }),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 16),
        Column(
          spacing: 6,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              LocaleKeys.reservation_date.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SalonTimezoneNotice(),
          ],
        ),
        const SizedBox(height: 8),
        BorderlessTextField(
          enabled: false,
          controller: dateFieldController,
          onTap: () async {
            final DateTime? pickedDate = await DateTimeHelper.datePicker(
              context: context,
              title: LocaleKeys.reservation_date.tr(),
              initialDate: selectedDateTime,
            );

            if (pickedDate == null) {
              return;
            }

            setState(() {
              selectedDateTime = DateTime(
                pickedDate.year,
                pickedDate.month,
                pickedDate.day,
                selectedDateTime.hour,
                selectedDateTime.minute,
              );
              dateFieldController.text = selectedDateTime.formatDate(
                dateFormat: dateFormat,
              );
            });
          },
          labelWidget: Text(LocaleKeys.reservation_date.tr()),
          suffixWidget: const Icon(
            Icons.calendar_today_rounded,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) =>
                  ToggleButtons(
                    constraints: BoxConstraints(
                      minWidth: (constraints.maxWidth / 2) - 1.5,
                      maxWidth: (constraints.maxWidth / 2) - 1.5,
                    ),
                    isSelected: <bool>[isQuickTimeMode, !isQuickTimeMode],
                    onPressed: (int idx) {
                      final bool pickQuick = idx == 0;
                      if (GetIt.I.isRegistered<EventSender>()) {
                        GetIt.I<EventSender>().addEvent(
                          AnalyticsEvent(
                            pickQuick
                                ? ShareekEventTags
                                      .instance
                                      .pickTimeFilterClicked
                                : ShareekEventTags
                                      .instance
                                      .customTimeFilterClicked,
                          ),
                        );
                      }
                      setState(() => isQuickTimeMode = pickQuick);
                    },
                    children: <Widget>[
                      ToggleOption(
                        isSelected: isQuickTimeMode,
                        title: LocaleKeys.choose_time.tr(),
                      ),
                      ToggleOption(
                        isSelected: !isQuickTimeMode,
                        title: LocaleKeys.custom_time.tr(),
                      ),
                    ],
                  ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (isQuickTimeMode)
          QuickTimePicker(
            selected: selectedDateTime,
            intervalMinutes: 5,
            isDisabled: false,
            onSelect: (DateTime dateTime) {
              setState(() {
                selectedDateTime = DateTime(
                  selectedDateTime.year,
                  selectedDateTime.month,
                  selectedDateTime.day,
                  dateTime.hour,
                  dateTime.minute,
                );
                dateFieldController.text = selectedDateTime.formatDate(
                  dateFormat: dateFormat,
                );
              });
            },
          )
        else
          // Use the same wheel picker UI as `AdvancedTimePicker` so the
          // quick-booking sheet visually matches the New Reservation flow.
          SizedBox(
            height: 300,
            child: ScrollConfiguration(
              behavior: kIsWeb
                  ? const ScrollBehavior().copyWith(
                      dragDevices: <PointerDeviceKind>{PointerDeviceKind.mouse},
                    )
                  : const ScrollBehavior(),
              child: Localizations(
                locale: kEnLocale,
                delegates: const <LocalizationsDelegate<dynamic>>[
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                child: CupertinoDatePicker(
                  key: ValueKey<DateTime>(selectedDateTime),
                  initialDateTime: selectedDateTime,
                  use24hFormat: false,
                  mode: CupertinoDatePickerMode.time,
                  onDateTimeChanged: (DateTime dateTime) {
                    setState(() {
                      selectedDateTime = DateTime(
                        selectedDateTime.year,
                        selectedDateTime.month,
                        selectedDateTime.day,
                        dateTime.hour,
                        dateTime.minute,
                      );
                      dateFieldController.text = selectedDateTime.formatDate(
                        dateFormat: dateFormat,
                      );
                    });
                  },
                ),
              ),
            ),
          ),
        const Spacer(),
        IndicatorButton(
          text: LocaleKeys.create_new_appointment.tr(),
          isLoading: _isCreating,
          isEnabled: selectedSpecialistId != null && !_isCreating,
          onPressed: () {
            if (selectedSpecialistId == null || _isCreating) return;

            final dynamic defaultPaymentMethod = context
                .read<UserSettingsCubit>()
                .state
                .userPreferences
                .defaultPaymentMethod;

            final Reservation initReservation = Reservation(
              createdBy: homeState.user?.id ?? '0',
              specialistId: selectedSpecialistId ?? '0',
              closingCause: '',
              totalPriceCredit: 0,
              totalPriceCash: 0,
              totalPrice: 0,
              actualPrice: 0,
              discount: 0,
              totalTax: 0,
              tax: 0.15,
              startTime: selectedDateTime,
              finishTime: selectedDateTime.add(const Duration(minutes: 30)),
              status: ElementStatus.active,
              services: const <Service>[],
              servicesPackage: const <ServicesPackage>[],
              timeCreated: DateTime.now(),
              paymentMethod: defaultPaymentMethod,
            );

            _createReservation(context, initReservation);
          },
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
