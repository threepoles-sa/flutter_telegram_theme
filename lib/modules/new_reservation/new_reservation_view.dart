import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/double_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';

@RoutePage()
class NewReservationView extends StatelessWidget {
  const NewReservationView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const EdgeInsetsGeometry widgetPadding =
        EdgeInsets.symmetric(vertical: 12, horizontal: 26);
    final String languageCode = context.languageCode;
    final Size size = context.mediaQuery.size;

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.adding_reservation.tr()),
        automaticallyImplyLeading: true,
      ),
      body: BlocProvider<NewReservationCubit>(
        create: (BuildContext context) {
          final AppServices appServices = GetIt.I.get<AppServices>();

          return NewReservationCubit(
            ReservationRepository(
              salonId: appServices.salonId,
              specialistId: appServices.currentSpecialist?.id,
              isUserSpecialist: appServices.isUserSpecialist,
              apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
            ),
            ServicesRepository(
              salonId: appServices.salonId,
              apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
            ),
          );
        },
        child: BlocBuilder<NewReservationCubit, NewReservationState>(
          buildWhen:
              (NewReservationState previous, NewReservationState current) =>
                  previous.moduleStatus != current.moduleStatus,
          builder: (BuildContext context, NewReservationState state) {
            Future.delayed(const Duration(seconds: 2)).then(
              (value) => context.read<NewReservationCubit>().insertSalonData(),
            );

            return state.moduleStatus.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : ListView(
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
                                    Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  decoration: const BoxDecoration(
                                    borderRadius: kDefaultRadius,
                                    color: kLighterGrayColor,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: <Widget>[
                                        // Is done
                                        GestureDetector(
                                          onTap: () => context
                                              .read<NewReservationCubit>()
                                              .updateReservationStatus(false),
                                          child: AnimatedContainer(
                                            duration: kThemeAnimationDuration,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                            height: 30,
                                            decoration: BoxDecoration(
                                              borderRadius: kDefaultRadius,
                                              color: state.isDone
                                                  ? kLighterGrayColor
                                                  : Colors.white,
                                              boxShadow: state.isDone
                                                  ? null
                                                  : <BoxShadow>[
                                                      const BoxShadow(
                                                        color: kLightGrayColor,
                                                        blurRadius: 4,
                                                        offset: Offset(0, 2),
                                                      ),
                                                    ],
                                            ),
                                            child: Center(
                                              child: Text(
                                                LocaleKeys.completed.tr(),
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        // New
                                        GestureDetector(
                                          onTap: () => context
                                              .read<NewReservationCubit>()
                                              .updateReservationStatus(true),
                                          child: AnimatedContainer(
                                            duration: kThemeAnimationDuration,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                            height: 30,
                                            decoration: BoxDecoration(
                                              borderRadius: kDefaultRadius,
                                              color: state.isDone
                                                  ? Colors.white
                                                  : kLighterGrayColor,
                                              boxShadow: state.isDone
                                                  ? <BoxShadow>[
                                                      const BoxShadow(
                                                        color: kLightGrayColor,
                                                        blurRadius: 4,
                                                        offset: Offset(0, 2),
                                                      ),
                                                    ]
                                                  : null,
                                            ),
                                            child: Center(
                                              child: Text(
                                                LocaleKeys.new_word.tr(),
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            //Time
                            Theme(
                              data: ThemeData(
                                cupertinoOverrideTheme: CupertinoThemeData(
                                  primaryColor: kPrimaryColor,
                                  brightness: Brightness.light,
                                  textTheme: CupertinoTextThemeData(
                                    dateTimePickerTextStyle:
                                        textTheme.titleLarge?.copyWith(
                                      color: kPrimaryColor,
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
                                    child: BlocBuilder<NewReservationCubit,
                                        NewReservationState>(
                                      builder: (
                                        BuildContext context,
                                        NewReservationState state,
                                      ) =>
                                          NotificationListener<
                                              UserScrollNotification>(
                                        child: CupertinoDatePicker(
                                          initialDateTime: DateTime.now(),
                                          use24hFormat: false,
                                          mode: CupertinoDatePickerMode.time,
                                          onDateTimeChanged:
                                              (DateTime dateTime) {
                                            context
                                                .read<NewReservationCubit>()
                                                .updateSelectedTime(dateTime);
                                          },
                                        ),
                                        onNotification:
                                            (UserScrollNotification value) {
                                          value.direction ==
                                                  ScrollDirection.idle
                                              ? context
                                                  .read<NewReservationCubit>()
                                                  .updateRequestStatus(
                                                    RequestStatus.initial,
                                                  )
                                              : context
                                                  .read<NewReservationCubit>()
                                                  .validateForm();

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

                      // Specialist title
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

                      // Specialist list
                      SizedBox(
                        height: 110,
                        child: BlocBuilder<NewReservationCubit,
                            NewReservationState>(
                          buildWhen: (
                            NewReservationState previous,
                            NewReservationState current,
                          ) =>
                              previous.availableSpecialists !=
                                  current.availableSpecialists ||
                              previous.selectedSpecialist !=
                                  current.selectedSpecialist,
                          builder: (
                            BuildContext context,
                            NewReservationState state,
                          ) =>
                              ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            children: <Widget>[
                              for (Specialist specialist
                                  in state.availableSpecialists)
                                SmallSpecialistCard(
                                  specialist: specialist,
                                  isSelected:
                                      state.selectedSpecialist == specialist,
                                  onTap: () => context
                                      .read<NewReservationCubit>()
                                      .onSelectSpecialist(specialist),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Services picker
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                        child: GestureDetector(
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

                            await CustomBottomSheet.show(
                              context,
                              height: size.height * 0.7,
                              title: LocaleKeys.select_service_and_package.tr(),
                              widget: StatefulBuilder(
                                builder: (BuildContext context, setter) {
                                  final List<Service> foundedServices =
                                      availableServices.search(searchQuery);
                                  final List<ServicesPackage>
                                      foundedServicesPackages =
                                      availableServicesPackages
                                          .search(searchQuery);

                                  return Column(
                                    children: <Widget>[
                                      // Search bar
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 24.0),
                                        child: BorderlessTextField(
                                          labelWidget: Text(
                                            LocaleKeys.search.tr(),
                                          ),
                                          onChanged: (String value) => setter(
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
                                        child: ListView(
                                          children: <Widget>[
                                            for (ServicesPackage servicePackage
                                                in foundedServicesPackages)
                                              GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: () => setter(
                                                  () => selectedServicesPackages
                                                      .onSelect(
                                                    servicePackage,
                                                  ),
                                                ),
                                                child: ListTile(
                                                  contentPadding:
                                                      const EdgeInsets.all(0),
                                                  title: Row(
                                                    children: <Widget>[
                                                      Checkbox(
                                                        value:
                                                            selectedServicesPackages
                                                                .contains(
                                                          servicePackage,
                                                        ),
                                                        onChanged:
                                                            (bool? value) {},
                                                      ),
                                                      Text(
                                                        servicePackage.getName(
                                                          languageCode,
                                                        ),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                    ],
                                                  ),
                                                  trailing: Text(
                                                    '${servicePackage.price.toCurrency} ${LocaleKeys.sar.tr()}',
                                                    style: textTheme.bodyLarge,
                                                  ),
                                                ),
                                              ),
                                            for (Service service
                                                in foundedServices)
                                              GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: () => setter(
                                                  () =>
                                                      selectedService.onSelect(
                                                    service,
                                                  ),
                                                ),
                                                child: ListTile(
                                                  title: Text(
                                                    service
                                                        .getName(languageCode),
                                                  ),
                                                  trailing: Checkbox(
                                                    value: selectedService
                                                        .contains(service),
                                                    onChanged: (bool? value) =>
                                                        setter(
                                                      () => selectedService
                                                          .onSelect(service),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              // Title & Selected services list
                              Column(
                                children: <Widget>[
                                  // Title
                                  RichText(
                                    text: TextSpan(
                                      text: LocaleKeys
                                          .select_service_and_package
                                          .tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kBlackColor,
                                      ),
                                      children: <InlineSpan>[
                                        TextSpan(
                                          text: ' *',
                                          style:
                                              textTheme.titleMedium?.copyWith(
                                            color: kRedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Selected services list
                                  OverflowBar(
                                    spacing: 6,
                                    textDirection: TextDirection.ltr,
                                    children: <Widget>[
                                      for (ServicesPackage service
                                          in state.selectedServicesPackages)
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: kWhiteColor50,
                                            borderRadius:
                                                BorderRadius.circular(50),
                                          ),
                                          child: Text(
                                            service.getName(languageCode),
                                            style: textTheme.labelLarge!
                                                .copyWith(color: kGrayColor500),
                                          ),
                                        ),
                                      for (Service service
                                          in state.selectedServices)
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: kWhiteColor50,
                                            borderRadius:
                                                BorderRadius.circular(50),
                                          ),
                                          child: Text(
                                            service.getName(languageCode),
                                            style: textTheme.labelLarge!
                                                .copyWith(color: kGrayColor500),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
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
                              previous.isCustomerDataEnabled !=
                                  current.isCustomerDataEnabled,
                          builder: (BuildContext context,
                                  NewReservationState state) =>
                              GestureDetector(
                            onTap: () => context
                                .read<NewReservationCubit>()
                                .updateCustomerDataStatus(),
                            child: Row(
                              // CheckBox
                              children: <Widget>[
                                Checkbox(
                                  value: state.isCustomerDataEnabled,
                                  onChanged: (bool? value) {},
                                ),

                                // Title
                                Text(
                                  LocaleKeys.customer_information.tr(),
                                  style: textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Confirm button
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18.0),
                        child: BlocBuilder<NewReservationCubit,
                            NewReservationState>(
                          buildWhen: (
                            NewReservationState previous,
                            NewReservationState current,
                          ) =>
                              previous.requestStatus != current.requestStatus,
                          builder: (
                            BuildContext context,
                            NewReservationState state,
                          ) =>
                              IndicatorButton(
                            text: LocaleKeys.next.tr(),
                            isLoading: state.requestStatus.isLoading,
                            isEnabled: state.requestStatus.isReady,
                            onPressed: () {},
                          ),
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }
}
