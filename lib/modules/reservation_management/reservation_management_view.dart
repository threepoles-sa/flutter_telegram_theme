import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/on_initialized.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/reservation_card.dart';
import 'package:salon_template/widgets/reservation_purchase_shimmer_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class ReservationManagementView extends StatefulWidget {
  const ReservationManagementView({super.key});

  @override
  State<ReservationManagementView> createState() =>
      _ReservationManagementViewState();
}

class _ReservationManagementViewState extends State<ReservationManagementView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
  late final Salon salon = appServices.salon ?? kNullSalon;
  late final User user = appServices.user ?? kNullUser;
  FilterData? localFilterData;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // GetIt.I.isRegistered<SetupSalonHelper>()
      //     ? GetIt.I.get<SetupSalonHelper>().checkSetup(
      //           context: context,
      //           isSpecialistsCompleted: ((salon.specialists.length) > 1),
      //           isServicesCompleted: salon.services.isNotBlank,
      //           isWorkingHoursCompleted: salon.weekDays.isNotEmpty,
      //           onCompleteSetup: () =>
      //               AutoTabsRouter.of(context).setActiveIndex(3),
      //         )
      //     : null;

      appServices.checkSetup(
        context: context,
        onCompleteSetup: () => AutoTabsRouter.of(context).setActiveIndex(3),
      );
    });

    if (GetIt.I.isRegistered<OnInitialized>()) {
      GetIt.I.get<OnInitialized>().call(context: context);

      // Unregister the OnInitialized callback after it is called.
      GetIt.I.unregister<OnInitialized>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    const EdgeInsetsGeometry filterBoxMargin = EdgeInsets.symmetric(
      horizontal: 4,
    );
    final StackRouter appRouter = context.appRouter;
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;
    final EasyRefreshController easyRefreshController = EasyRefreshController();
    final ScrollController scrollController = ScrollController();

    bool isFunctionActionAccessible({
      FunctionAction action = FunctionAction.other,
    }) => appServices.isFunctionAccessible(
      action: action,
      showSheet: true,
      context: context,
    );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.the_reservations.tr())),
        body: BlocProvider<ReservationManagementCubit>(
          create: (BuildContext context) {
            final ReservationManagementCubit cubit = ReservationManagementCubit(
              ReservationRepository(
                apiBaseHelper: apiBaseHelper,
                salonId: salon.id,
                userId: user.id ?? '0',
              ),
              ServicesRepository(
                apiBaseHelper: apiBaseHelper,
                salonId: salon.id,
                userId: user.id ?? '0',
              ),
              UserRepository(
                apiBaseHelper: apiBaseHelper,
                salonId: salon.id,
                userId: user.id ?? '0',
              ),
              appServices.appSettingsCache,
              isDemoMode: salon.status.isDemo,
              currentUser: user,
            );

            // Register the cubit with GetIt.
            // It is necessary to register the cubit with GetIt to be able to access it from navigation bar when adding a new reservation.
            if (!GetIt.I.isRegistered<ReservationManagementCubit>()) {
              GetIt.I.registerSingleton(cubit);
              GetIt.I.allReady();
            }

            return cubit;
          },
          child: Column(
            children: <Widget>[
              // Filter
              BlocBuilder<
                ReservationManagementCubit,
                ReservationManagementState
              >(
                builder: (
                  BuildContext context,
                  ReservationManagementState state,
                ) {
                  final FilterData filterData = state.filterData;
                  return SizedBox(
                    height: 60,
                    child: Row(
                      children: <Widget>[
                        // Clear all filters
                        // It will clear all filters and refresh the reservations list.
                        // It will show with animation only if there is at least one filter applied.
                        AnimatedContainer(
                          key: const ValueKey<String>('clear_all_filters'),
                          duration: const Duration(seconds: 3),
                          // layoutBuilder: (
                          //   Widget? currentChild,
                          //   List<Widget> previousChildren,
                          // ) =>
                          //     SlideTransition(
                          //   position: Tween<Offset>(
                          //     begin: const Offset(0, 1),
                          //     end: Offset.zero,
                          //   ).animate(CurvedAnimation(
                          //     parent: const AlwaysStoppedAnimation(1),
                          //     curve: Curves.easeInOut,
                          //   )),
                          //   child: currentChild,
                          // ),
                          child:
                              filterData.statuses.isEmpty &&
                                      filterData.paymentMethods.isEmpty &&
                                      (filterData.specialistsIds.isEmpty ||
                                          user.role.isSpecialist) &&
                                      filterData.servicesIds.isEmpty &&
                                      filterData.servicesPackageIds.isEmpty &&
                                      filterData.statuses.isEmpty &&
                                      filterData.startDate == null &&
                                      filterData.endDate == null
                                  ? const SizedBox(
                                    key: ValueKey<bool>(false),
                                    width: 0,
                                  )
                                  : Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 10,
                                    ),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    decoration: kContainerDecoration.copyWith(
                                      color: kWhiteColor,
                                      border: Border.all(
                                        color: kWhiteColor200,
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: GestureDetector(
                                      onTap: () {
                                        localFilterData = FilterData(
                                          sortBy: SortBy.oldest,
                                          specialistsIds:
                                              user.role.isSpecialist
                                                  ? <String>[user.id ?? '']
                                                  : <String>[],
                                        );
                                        easyRefreshController.callRefresh(
                                          force: true,
                                          scrollController: scrollController,
                                        );
                                      },
                                      child: Text(
                                        LocaleKeys.clear_all.tr(),
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: kRedColor,
                                        ),
                                      ),
                                    ),
                                  ),
                        ),
                        Expanded(
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14.0,
                              vertical: 12.0,
                            ),
                            children: <Widget>[
                              // Sort by
                              FilterBox(
                                title:
                                    filterData.sortBy?.name.tr() ??
                                    LocaleKeys.sort.tr(),
                                isEnabled: filterData.sortBy != null,
                                margin: filterBoxMargin,
                                onTap: () {
                                  if (!isFunctionActionAccessible(
                                    action: FunctionAction.localAction,
                                  )) {
                                    return;
                                  }
                                  SortBy? sortBy = filterData.sortBy;

                                  CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.sort_by.tr(),
                                    height: 400,
                                    widget:
                                        (
                                          BuildContext sheetContext,
                                        ) => StatefulBuilder(
                                          builder:
                                              (
                                                BuildContext statefulContext,
                                                setState,
                                              ) => Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys.sort_purchases_by
                                                        .tr(),
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                          color:
                                                              kDarkWhiteColor500,
                                                        ),
                                                  ),
                                                  kVerticalSpace,

                                                  // Oldest
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () {
                                                      sortBy =
                                                          sortBy == null ||
                                                                  !sortBy!
                                                                      .isOldest
                                                              ? SortBy.oldest
                                                              : null;
                                                      setState(() {});
                                                    },
                                                    child: ListTile(
                                                      horizontalTitleGap: 0,
                                                      shape: InputBorder.none,
                                                      title: Text(
                                                        LocaleKeys.oldest.tr(),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                      leading: Checkbox(
                                                        value:
                                                            sortBy?.isOldest ??
                                                            false,
                                                        onChanged: (
                                                          bool? value,
                                                        ) {
                                                          sortBy =
                                                              (value ?? false)
                                                                  ? SortBy
                                                                      .oldest
                                                                  : null;
                                                          setState(() {});
                                                        },
                                                      ),
                                                    ),
                                                  ),

                                                  // Newer
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () {
                                                      sortBy =
                                                          sortBy == null ||
                                                                  !sortBy!
                                                                      .isNewest
                                                              ? SortBy.newest
                                                              : null;
                                                      setState(() {});
                                                    },
                                                    child: ListTile(
                                                      horizontalTitleGap: 0,
                                                      shape: InputBorder.none,
                                                      title: Text(
                                                        LocaleKeys.newest.tr(),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                      leading: Checkbox(
                                                        value:
                                                            sortBy?.isNewest ??
                                                            false,
                                                        onChanged: (
                                                          bool? value,
                                                        ) {
                                                          sortBy =
                                                              (value ?? false)
                                                                  ? SortBy
                                                                      .newest
                                                                  : null;
                                                          setState(() {});
                                                        },
                                                      ),
                                                    ),
                                                  ),

                                                  // High price
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () {
                                                      sortBy =
                                                          sortBy == null ||
                                                                  !(sortBy?.isHighest ??
                                                                      true)
                                                              ? SortBy.highest
                                                              : null;
                                                      setState(() {});
                                                    },
                                                    child: ListTile(
                                                      horizontalTitleGap: 0,
                                                      shape: InputBorder.none,
                                                      title: Text(
                                                        LocaleKeys
                                                            .the_highest_cost
                                                            .tr(),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                      leading: Checkbox(
                                                        value:
                                                            sortBy?.isHighest ??
                                                            false,
                                                        onChanged: (
                                                          bool? value,
                                                        ) {
                                                          sortBy =
                                                              (value ?? false)
                                                                  ? SortBy
                                                                      .highest
                                                                  : null;
                                                          setState(() {});
                                                        },
                                                      ),
                                                    ),
                                                  ),

                                                  // Low price
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () {
                                                      sortBy =
                                                          sortBy == null ||
                                                                  !sortBy!
                                                                      .isLowest
                                                              ? SortBy.lowest
                                                              : null;
                                                      setState(() {});
                                                    },
                                                    child: ListTile(
                                                      horizontalTitleGap: 0,
                                                      shape: InputBorder.none,
                                                      title: Text(
                                                        LocaleKeys
                                                            .the_lowest_cost
                                                            .tr(),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                      leading: Checkbox(
                                                        value:
                                                            sortBy?.isLowest ??
                                                            false,
                                                        onChanged: (
                                                          bool? value,
                                                        ) {
                                                          sortBy =
                                                              (value ?? false)
                                                                  ? SortBy
                                                                      .lowest
                                                                  : null;
                                                          setState(() {});
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),

                                                  Row(
                                                    children: <Widget>[
                                                      // Apply button
                                                      Expanded(
                                                        flex: 4,
                                                        child: ElevatedButton(
                                                          onPressed: () {
                                                            localFilterData =
                                                                state.filterData
                                                                    .copyWith(
                                                                      sortBy:
                                                                          sortBy,
                                                                    );
                                                            context
                                                                .read<
                                                                  ReservationManagementCubit
                                                                >()
                                                                .resortReservations(
                                                                  sortBy:
                                                                      sortBy,
                                                                );
                                                            appRouter.maybePop(
                                                              true,
                                                            );
                                                          },
                                                          child: Text(
                                                            LocaleKeys
                                                                .show_results
                                                                .tr(),
                                                          ),
                                                        ),
                                                      ),
                                                      kHorizontalSpace,

                                                      // Reset button
                                                      Expanded(
                                                        flex: 2,
                                                        child: ElevatedButton(
                                                          onPressed: () {
                                                            setState(() {
                                                              sortBy =
                                                                  SortBy.newest;
                                                            });
                                                          },
                                                          style:
                                                              kElevatedOutlinedButtonTheme,
                                                          child: Text(
                                                            LocaleKeys.reset
                                                                .tr(),
                                                            style: elevatedButtonStyle
                                                                ?.textStyle
                                                                ?.resolve(
                                                                  WidgetState
                                                                      .values
                                                                      .toSet(),
                                                                )
                                                                ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor500,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                        ),
                                  );
                                },
                              ),

                              // Reservation status
                              FilterBox(
                                title:
                                    filterData.statuses.isNotBlank
                                        ? filterData.statuses
                                            .map(
                                              (ElementStatus e) => e.name.tr(),
                                            )
                                            .join(', ')
                                        : LocaleKeys.reservation_status.tr(),
                                isEnabled: filterData.statuses.isNotEmpty,
                                margin: filterBoxMargin,
                                onTap: () {
                                  if (!isFunctionActionAccessible(
                                    action: FunctionAction.localAction,
                                  )) {
                                    return;
                                  }
                                  List<ElementStatus> reservationStatus =
                                      filterData.statuses.toList();

                                  CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.reservation_status.tr(),
                                    height: 350,
                                    widget:
                                        (
                                          BuildContext sheetContext,
                                        ) => StatefulBuilder(
                                          builder:
                                              (
                                                BuildContext statefulContext,
                                                setState,
                                              ) => Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys.sort_purchases_by
                                                        .tr(),
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                          color:
                                                              kDarkWhiteColor500,
                                                        ),
                                                  ),
                                                  kVerticalSpace,

                                                  // New or late
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () {
                                                      setState(() {
                                                        reservationStatus
                                                            .onSelect(
                                                              ElementStatus
                                                                  .active,
                                                            );
                                                      });
                                                    },
                                                    child: ListTile(
                                                      horizontalTitleGap: 0,
                                                      shape: InputBorder.none,
                                                      title: Text(
                                                        LocaleKeys.new_word
                                                            .tr(),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                      leading: Checkbox(
                                                        value: reservationStatus
                                                            .contains(
                                                              ElementStatus
                                                                  .active,
                                                            ),
                                                        onChanged: (
                                                          bool? value,
                                                        ) {
                                                          setState(() {
                                                            reservationStatus
                                                                .onSelect(
                                                                  ElementStatus
                                                                      .active,
                                                                );
                                                          });
                                                        },
                                                      ),
                                                    ),
                                                  ),

                                                  // Completed
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () {
                                                      reservationStatus
                                                          .onSelect(
                                                            ElementStatus
                                                                .completed,
                                                          );
                                                      setState(() {});
                                                    },
                                                    child: ListTile(
                                                      horizontalTitleGap: 0,
                                                      shape: InputBorder.none,
                                                      title: Text(
                                                        LocaleKeys.completed
                                                            .tr(),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                      leading: Checkbox(
                                                        value: reservationStatus
                                                            .contains(
                                                              ElementStatus
                                                                  .completed,
                                                            ),
                                                        onChanged: (
                                                          bool? value,
                                                        ) {
                                                          reservationStatus
                                                              .onSelect(
                                                                ElementStatus
                                                                    .completed,
                                                              );
                                                          setState(() {});
                                                        },
                                                      ),
                                                    ),
                                                  ),

                                                  // Cancelled
                                                  GestureDetector(
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    onTap: () {
                                                      reservationStatus
                                                          .onSelect(
                                                            ElementStatus
                                                                .canceled,
                                                          );
                                                      setState(() {});
                                                    },
                                                    child: ListTile(
                                                      horizontalTitleGap: 0,
                                                      shape: InputBorder.none,
                                                      title: Text(
                                                        LocaleKeys.cancelled
                                                            .tr(),
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                      leading: Checkbox(
                                                        value: reservationStatus
                                                            .contains(
                                                              ElementStatus
                                                                  .canceled,
                                                            ),
                                                        onChanged: (
                                                          bool? value,
                                                        ) {
                                                          reservationStatus
                                                              .onSelect(
                                                                ElementStatus
                                                                    .canceled,
                                                              );
                                                          setState(() {});
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                  const Spacer(),

                                                  Row(
                                                    children: <Widget>[
                                                      // Apply button
                                                      Expanded(
                                                        flex: 4,
                                                        child: ElevatedButton(
                                                          child: Text(
                                                            LocaleKeys
                                                                .show_results
                                                                .tr(),
                                                          ),
                                                          onPressed: () {
                                                            appRouter
                                                                .maybePop();
                                                            // First, update the local filter data.
                                                            localFilterData =
                                                                filterData.copyWith(
                                                                  statuses:
                                                                      reservationStatus,
                                                                );

                                                            // Then, call the refresh method, and pass the local filter data to updateReservationGroup
                                                            easyRefreshController
                                                                .callRefresh(
                                                                  scrollController:
                                                                      scrollController,
                                                                );
                                                          },
                                                        ),
                                                      ),
                                                      kHorizontalSpace,

                                                      // Reset button
                                                      Expanded(
                                                        flex: 2,
                                                        child: ElevatedButton(
                                                          onPressed: () {
                                                            setState(() {
                                                              reservationStatus =
                                                                  <
                                                                    ElementStatus
                                                                  >[];
                                                            });
                                                          },
                                                          style:
                                                              kElevatedOutlinedButtonTheme,
                                                          child: Text(
                                                            LocaleKeys.reset
                                                                .tr(),
                                                            style: elevatedButtonStyle
                                                                ?.textStyle
                                                                ?.resolve(
                                                                  WidgetState
                                                                      .values
                                                                      .toSet(),
                                                                )
                                                                ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor500,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                        ),
                                  );
                                },
                              ),

                              // Payment method
                              FilterBox(
                                title:
                                    filterData.paymentMethods.isNotBlank
                                        ? filterData.paymentMethods
                                            .map(
                                              (PaymentMethod e) => e.name.tr(),
                                            )
                                            .join(', ')
                                        : LocaleKeys.payment_method.tr(),
                                margin: filterBoxMargin,
                                isEnabled: filterData.paymentMethods.isNotEmpty,
                                onTap: () {
                                  if (!isFunctionActionAccessible(
                                    action: FunctionAction.localAction,
                                  )) {
                                    return;
                                  }
                                  List<PaymentMethod> selectedPaymentMethods =
                                      filterData.paymentMethods.toList();

                                  CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.payment_method.tr(),
                                    height: 300,
                                    widget:
                                        (
                                          BuildContext sheetContext,
                                        ) => StatefulBuilder(
                                          builder:
                                              (
                                                BuildContext setStateContext,
                                                setState,
                                              ) => Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  // Payment methods list
                                                  Expanded(
                                                    child: ListView.builder(
                                                      itemCount:
                                                          PaymentMethod
                                                              .values
                                                              .length,
                                                      itemBuilder: (
                                                        BuildContext context,
                                                        int i,
                                                      ) {
                                                        final PaymentMethod
                                                        paymentMethod =
                                                            PaymentMethod
                                                                .values[i];
                                                        final bool isSelected =
                                                            selectedPaymentMethods
                                                                .contains(
                                                                  paymentMethod,
                                                                );
                                                        return ListTile(
                                                          shape:
                                                              InputBorder.none,
                                                          horizontalTitleGap: 0,
                                                          onTap: () {
                                                            if (isSelected) {
                                                              selectedPaymentMethods
                                                                  .remove(
                                                                    paymentMethod,
                                                                  );
                                                            } else {
                                                              selectedPaymentMethods
                                                                  .add(
                                                                    paymentMethod,
                                                                  );
                                                            }
                                                            setState(() {});
                                                          },
                                                          title: Text(
                                                            paymentMethod.name
                                                                .tr(),
                                                            style:
                                                                textTheme
                                                                    .bodyLarge,
                                                          ),
                                                          leading: Checkbox(
                                                            value: isSelected,
                                                            onChanged: (
                                                              bool? value,
                                                            ) {
                                                              if (value !=
                                                                  null) {
                                                                if (value) {
                                                                  selectedPaymentMethods
                                                                      .add(
                                                                        paymentMethod,
                                                                      );
                                                                } else {
                                                                  selectedPaymentMethods
                                                                      .remove(
                                                                        paymentMethod,
                                                                      );
                                                                }
                                                                setState(() {});
                                                              }
                                                            },
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),

                                                  // Buttons
                                                  Row(
                                                    children: <Widget>[
                                                      // Apply button
                                                      Expanded(
                                                        flex: 4,
                                                        child: ElevatedButton(
                                                          onPressed: () {
                                                            appRouter
                                                                .maybePop();
                                                            // First, update the local filter data.
                                                            localFilterData =
                                                                filterData.copyWith(
                                                                  paymentMethods:
                                                                      selectedPaymentMethods,
                                                                );

                                                            // Then, call the refresh method, and pass the local filter data to updateReservationGroup
                                                            easyRefreshController
                                                                .callRefresh(
                                                                  force: true,
                                                                  scrollController:
                                                                      scrollController,
                                                                );
                                                          },
                                                          child: Text(
                                                            LocaleKeys
                                                                .show_results
                                                                .tr(),
                                                          ),
                                                        ),
                                                      ),
                                                      kHorizontalSpace,

                                                      // Reset button
                                                      Expanded(
                                                        flex: 2,
                                                        child: ElevatedButton(
                                                          onPressed: () {
                                                            setState(() {
                                                              selectedPaymentMethods =
                                                                  <
                                                                    PaymentMethod
                                                                  >[];
                                                            });
                                                          },
                                                          style:
                                                              kElevatedOutlinedButtonTheme,
                                                          child: Text(
                                                            LocaleKeys.reset
                                                                .tr(),
                                                            style: elevatedButtonStyle
                                                                ?.textStyle
                                                                ?.resolve(
                                                                  WidgetState
                                                                      .values
                                                                      .toSet(),
                                                                )
                                                                ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor500,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                        ),
                                  );
                                },
                              ),

                              // Date
                              FilterBox(
                                title:
                                    filterData.startDate != null
                                        ? LocaleKeys.custom.tr()
                                        : LocaleKeys.date.tr(),
                                isEnabled: filterData.startDate != null,
                                margin: filterBoxMargin,
                                onTap: () {
                                  if (!isFunctionActionAccessible(
                                    action: FunctionAction.localAction,
                                  )) {
                                    return;
                                  }
                                  PickerDateRange? dateRange = PickerDateRange(
                                    filterData.startDate,
                                    filterData.endDate,
                                  );
                                  final DateRangePickerController
                                  dateRangeController =
                                      DateRangePickerController();
                                  bool isDateFilterFixed =
                                      filterData.isDateFilterFixed;
                                  bool isAllMonthsSelected =
                                      filterData.isAllMonthsSelected;
                                  final TextEditingController selectedYear =
                                      TextEditingController(
                                        text:
                                            (dateRange.startDate ??
                                                    DateTime.now())
                                                .year
                                                .toString(),
                                      );
                                  final PageController pageController =
                                      PageController(
                                        initialPage: isDateFilterFixed ? 1 : 0,
                                      );

                                  CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.date.tr(),
                                    height: 500,
                                    widget:
                                        (
                                          BuildContext sheetContext,
                                        ) => StatefulBuilder(
                                          builder:
                                              (
                                                BuildContext statefulContext,
                                                setState,
                                              ) => Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: <Widget>[
                                                  kVerticalSpace,

                                                  // Toggle date range or filter by month
                                                  Center(
                                                    child: ToggleButtons(
                                                      isSelected: <bool>[
                                                        !isDateFilterFixed,
                                                        isDateFilterFixed,
                                                      ],
                                                      onPressed: (int index) {
                                                        setState(() {
                                                          isDateFilterFixed =
                                                              index == 1;
                                                        });
                                                        pageController.animateToPage(
                                                          index,
                                                          duration:
                                                              kThemeAnimationDuration,
                                                          curve:
                                                              Curves.easeInOut,
                                                        );
                                                      },
                                                      children: <Widget>[
                                                        ToggleOption(
                                                          title:
                                                              LocaleKeys.range
                                                                  .tr(),
                                                          isSelected:
                                                              !isDateFilterFixed,
                                                          minWidth: 120,
                                                        ),
                                                        ToggleOption(
                                                          title:
                                                              LocaleKeys.months
                                                                  .tr(),
                                                          isSelected:
                                                              isDateFilterFixed,
                                                          minWidth: 120,
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  Expanded(
                                                    child: PageView(
                                                      controller:
                                                          pageController,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      children: <Widget>[
                                                        // Date range
                                                        SizedBox(
                                                          height: 480,
                                                          child: SfDateRangePicker(
                                                            selectionMode:
                                                                DateRangePickerSelectionMode
                                                                    .range,
                                                            view:
                                                                DateRangePickerView
                                                                    .month,
                                                            initialSelectedRange:
                                                                dateRange,
                                                            showActionButtons:
                                                                false,
                                                            toggleDaySelection:
                                                                true,
                                                            showTodayButton:
                                                                true,
                                                            showNavigationArrow:
                                                                true,
                                                            maxDate:
                                                                DateTime.now(),
                                                            headerHeight: 90,
                                                            onSubmit: (
                                                              Object? value,
                                                            ) {
                                                              if (value
                                                                  is PickerDateRange) {
                                                                dateRange =
                                                                    value;
                                                              }
                                                            },
                                                            onSelectionChanged:
                                                                (
                                                                  DateRangePickerSelectionChangedArgs
                                                                  args,
                                                                ) =>
                                                                    args.value
                                                                            is PickerDateRange
                                                                        ? dateRange =
                                                                            args.value
                                                                        : null,
                                                            headerStyle:
                                                                DateRangePickerHeaderStyle(
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  textStyle:
                                                                      textTheme
                                                                          .titleLarge,
                                                                ),
                                                          ),
                                                        ),

                                                        // Fixed month
                                                        Column(
                                                          children: <Widget>[
                                                            // Year field
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    vertical:
                                                                        12.0,
                                                                  ),
                                                              child: BorderlessTextField(
                                                                controller:
                                                                    selectedYear,
                                                                readOnly: true,
                                                                suffixWidget:
                                                                    const Icon(
                                                                      Icons
                                                                          .calendar_today_outlined,
                                                                      color:
                                                                          kBlackColor,
                                                                    ),
                                                                onTap:
                                                                    () async => CustomBottomSheet.show(
                                                                      statefulContext,
                                                                      height:
                                                                          350,
                                                                      confirmText:
                                                                          LocaleKeys
                                                                              .choose
                                                                              .tr(),
                                                                      onConfirm: (
                                                                        BuildContext
                                                                        context,
                                                                      ) {
                                                                        Navigator.of(
                                                                          context,
                                                                        ).pop();
                                                                      },
                                                                      widget:
                                                                          (
                                                                            BuildContext
                                                                            sheetContext,
                                                                          ) => SfDateRangePicker(
                                                                            controller:
                                                                                dateRangeController,
                                                                            selectionMode:
                                                                                DateRangePickerSelectionMode.single,
                                                                            view:
                                                                                DateRangePickerView.decade,
                                                                            confirmText:
                                                                                LocaleKeys.choose.tr(),
                                                                            cancelText:
                                                                                LocaleKeys.cancel.tr(),
                                                                            showActionButtons:
                                                                                false,
                                                                            initialSelectedDate:
                                                                                dateRange?.startDate,
                                                                            allowViewNavigation:
                                                                                false,
                                                                            onSelectionChanged: (
                                                                              DateRangePickerSelectionChangedArgs?
                                                                              dateTimeRange,
                                                                            ) {
                                                                              if (dateTimeRange !=
                                                                                  null) {
                                                                                final int
                                                                                year =
                                                                                    (dateTimeRange.value
                                                                                            as DateTime)
                                                                                        .year;
                                                                                selectedYear.text = year.toString();
                                                                                dateRange = PickerDateRange(
                                                                                  dateRange?.startDate?.copyWith(
                                                                                    year:
                                                                                        year,
                                                                                  ),
                                                                                  dateRange?.endDate?.copyWith(
                                                                                    year:
                                                                                        year,
                                                                                  ),
                                                                                );
                                                                                Navigator.of(
                                                                                  statefulContext,
                                                                                ).pop();
                                                                              }
                                                                            },
                                                                            onCancel: () {
                                                                              Navigator.of(
                                                                                statefulContext,
                                                                              ).pop();
                                                                            },
                                                                            rangeTextStyle:
                                                                                textTheme.bodyMedium,
                                                                            maxDate:
                                                                                DateTime.now(),
                                                                          ),
                                                                    ),
                                                              ),
                                                            ),

                                                            // Months selector
                                                            // Months
                                                            GridView.builder(
                                                              shrinkWrap: true,
                                                              physics:
                                                                  const NeverScrollableScrollPhysics(),
                                                              itemCount: 12,
                                                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                                                crossAxisCount:
                                                                    4,
                                                                mainAxisSpacing:
                                                                    1,
                                                                crossAxisSpacing:
                                                                    8,
                                                                childAspectRatio:
                                                                    16 / 9,
                                                              ),
                                                              itemBuilder: (
                                                                BuildContext
                                                                context,
                                                                int index,
                                                              ) {
                                                                final String
                                                                month =
                                                                    DateTimeUtils
                                                                        .months[index];
                                                                final bool
                                                                isCurrentMonth =
                                                                    DateTime.now()
                                                                        .month ==
                                                                    index + 1;
                                                                final bool
                                                                isSelected =
                                                                    dateRange
                                                                            ?.startDate
                                                                            ?.month ==
                                                                        index +
                                                                            1 &&
                                                                    !isAllMonthsSelected;

                                                                return GestureDetector(
                                                                  onTap: () {
                                                                    dateRange = PickerDateRange(
                                                                      DateTime.now().copyWith(
                                                                        month:
                                                                            index +
                                                                            1,
                                                                        day: 1,
                                                                        year: int.parse(
                                                                          selectedYear
                                                                              .text,
                                                                        ),
                                                                      ),
                                                                      DateTime.now().copyWith(
                                                                        month:
                                                                            index +
                                                                            1,
                                                                        day: 30,
                                                                        year: int.parse(
                                                                          selectedYear
                                                                              .text,
                                                                        ),
                                                                      ),
                                                                    );

                                                                    isAllMonthsSelected =
                                                                        false;
                                                                    setState(
                                                                      () {},
                                                                    );
                                                                  },
                                                                  child: Center(
                                                                    child: Container(
                                                                      width:
                                                                          double
                                                                              .maxFinite,
                                                                      decoration:
                                                                          isSelected
                                                                              ? BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(
                                                                                  kBorderRadius,
                                                                                ),
                                                                                color:
                                                                                    kPrimaryColor,
                                                                                border: Border.all(
                                                                                  color:
                                                                                      kPrimaryColor,
                                                                                ),
                                                                              )
                                                                              : BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(
                                                                                  kBorderRadius,
                                                                                ),
                                                                                color:
                                                                                    kWhiteColor100,
                                                                                border:
                                                                                    isCurrentMonth
                                                                                        ? Border.all(
                                                                                          color:
                                                                                              kPrimaryColor,
                                                                                        )
                                                                                        : null,
                                                                              ),
                                                                      child: Padding(
                                                                        padding: const EdgeInsets.symmetric(
                                                                          vertical:
                                                                              8.0,
                                                                          horizontal:
                                                                              15,
                                                                        ),
                                                                        child: Text(
                                                                          month
                                                                              .tr(),
                                                                          softWrap:
                                                                              false,
                                                                          textAlign:
                                                                              TextAlign.center,
                                                                          style: textTheme.titleSmall?.copyWith(
                                                                            fontWeight:
                                                                                FontWeight.w500,
                                                                            color:
                                                                                isSelected
                                                                                    ? kWhiteColor
                                                                                    : isCurrentMonth
                                                                                    ? kPrimaryColor
                                                                                    : kDarkWhiteColor500,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),

                                                            //Select all months option
                                                            Center(
                                                              child: Container(
                                                                decoration:
                                                                    isAllMonthsSelected
                                                                        ? BoxDecoration(
                                                                          borderRadius: const BorderRadius.all(
                                                                            Radius.circular(
                                                                              kBorderRadius,
                                                                            ),
                                                                          ),
                                                                          color:
                                                                              kPrimaryColor,
                                                                          border: Border.all(
                                                                            color:
                                                                                isAllMonthsSelected
                                                                                    ? kPrimaryColor
                                                                                    : kBlackColor.withOpacity(
                                                                                      0.8,
                                                                                    ),
                                                                          ),
                                                                        )
                                                                        : BoxDecoration(
                                                                          borderRadius: BorderRadius.circular(
                                                                            kBorderRadius,
                                                                          ),
                                                                          color:
                                                                              kWhiteColor100,
                                                                        ),
                                                                child: GestureDetector(
                                                                  onTap: () {
                                                                    final int
                                                                    year = int.parse(
                                                                      selectedYear
                                                                          .text,
                                                                    );
                                                                    setState(() {
                                                                      dateRange = PickerDateRange(
                                                                        DateTime(
                                                                          year,
                                                                          1,
                                                                          1,
                                                                        ),
                                                                        DateTime(
                                                                          year,
                                                                          12,
                                                                          31,
                                                                        ),
                                                                      );
                                                                      isAllMonthsSelected =
                                                                          !isAllMonthsSelected;
                                                                    });
                                                                  },
                                                                  child: Padding(
                                                                    padding: const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          8.0,
                                                                      horizontal:
                                                                          18,
                                                                    ),
                                                                    child: Text(
                                                                      LocaleKeys
                                                                          .all_months
                                                                          .tr(),
                                                                      style: textTheme.titleSmall?.copyWith(
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                        color:
                                                                            isAllMonthsSelected
                                                                                ? kWhiteColor
                                                                                : kDarkWhiteColor500,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // Buttons
                                                  Row(
                                                    children: <Widget>[
                                                      // Apply button
                                                      Expanded(
                                                        flex: 4,
                                                        child: ElevatedButton(
                                                          child: Text(
                                                            LocaleKeys
                                                                .show_results
                                                                .tr(),
                                                          ),
                                                          onPressed: () async {
                                                            appRouter
                                                                .maybePop();

                                                            // First, update the local filter data.
                                                            localFilterData = filterData.copyWith(
                                                              startDate:
                                                                  dateRange
                                                                      ?.startDate,
                                                              endDate:
                                                                  dateRange
                                                                      ?.endDate,
                                                              isDateFilterFixed:
                                                                  isDateFilterFixed,
                                                              isAllMonthsSelected:
                                                                  isAllMonthsSelected,
                                                            );

                                                            // Then, call the refresh method, and pass the local filter data to updateReservationGroup
                                                            easyRefreshController
                                                                .callRefresh(
                                                                  force: true,
                                                                  scrollController:
                                                                      scrollController,
                                                                );
                                                          },
                                                        ),
                                                      ),
                                                      kHorizontalSpace,

                                                      // Reset button
                                                      Expanded(
                                                        flex: 2,
                                                        child: ElevatedButton(
                                                          onPressed:
                                                              () => setState(() {
                                                                dateRange =
                                                                    null;
                                                                dateRangeController
                                                                        .selectedRange =
                                                                    null;
                                                              }),
                                                          style:
                                                              kElevatedOutlinedButtonTheme,
                                                          child: Text(
                                                            LocaleKeys.reset
                                                                .tr(),
                                                            style: elevatedButtonStyle
                                                                ?.textStyle
                                                                ?.resolve(
                                                                  WidgetState
                                                                      .values
                                                                      .toSet(),
                                                                )
                                                                ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor500,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                        ),
                                  );
                                },
                              ),

                              // Specialist (only for supervisor & salon owner)
                              if (user.role.isNotSpecialist)
                                FilterBox(
                                  title:
                                      filterData.specialistsIds.isNotBlank
                                          ? filterData.specialistsIds
                                              .map(
                                                (String e) =>
                                                    state.specialists
                                                        .firstWhere(
                                                          (User user) =>
                                                              user.id == e,
                                                        )
                                                        .name,
                                              )
                                              .join(', ')
                                          : LocaleKeys.specialist.tr(),
                                  isEnabled:
                                      filterData.specialistsIds.isNotEmpty,
                                  margin: filterBoxMargin,
                                  onTap: () {
                                    if (!isFunctionActionAccessible(
                                      action: FunctionAction.localAction,
                                    )) {
                                      return;
                                    }
                                    List<String> selectedSpecialistsIds =
                                        filterData.specialistsIds.toList();

                                    CustomBottomSheet.show(
                                      context,
                                      title: LocaleKeys.specialist.tr(),
                                      height: 500,
                                      widget:
                                          (
                                            BuildContext sheetContext,
                                          ) => StatefulBuilder(
                                            builder:
                                                (
                                                  BuildContext statefulContext,
                                                  setState,
                                                ) => Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    // Specialists list
                                                    Expanded(
                                                      child: ListView.builder(
                                                        itemCount:
                                                            state
                                                                .specialists
                                                                .length,
                                                        itemBuilder: (
                                                          BuildContext context,
                                                          int i,
                                                        ) {
                                                          final User
                                                          specialist =
                                                              state
                                                                  .specialists[i];
                                                          final bool
                                                          isSelected =
                                                              selectedSpecialistsIds
                                                                  .contains(
                                                                    specialist
                                                                        .id,
                                                                  );
                                                          return ListTile(
                                                            shape:
                                                                InputBorder
                                                                    .none,
                                                            horizontalTitleGap:
                                                                0,
                                                            onTap: () {
                                                              if (isSelected) {
                                                                selectedSpecialistsIds
                                                                    .remove(
                                                                      specialist
                                                                          .id,
                                                                    );
                                                              } else {
                                                                selectedSpecialistsIds
                                                                    .add(
                                                                      specialist
                                                                              .id ??
                                                                          'a',
                                                                    );
                                                              }
                                                              setState(() {});
                                                            },
                                                            title: Text(
                                                              specialist.name,
                                                              style:
                                                                  textTheme
                                                                      .bodyLarge,
                                                            ),
                                                            leading: Checkbox(
                                                              value: isSelected,
                                                              onChanged: (
                                                                bool? value,
                                                              ) {
                                                                if (value !=
                                                                    null) {
                                                                  if (value) {
                                                                    selectedSpecialistsIds.add(
                                                                      specialist
                                                                              .id ??
                                                                          'a',
                                                                    );
                                                                  } else {
                                                                    selectedSpecialistsIds
                                                                        .remove(
                                                                          specialist
                                                                              .id,
                                                                        );
                                                                  }
                                                                  setState(
                                                                    () {},
                                                                  );
                                                                }
                                                              },
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),

                                                    // Buttons
                                                    Row(
                                                      children: <Widget>[
                                                        // Apply button
                                                        Expanded(
                                                          flex: 4,
                                                          child: ElevatedButton(
                                                            child: Text(
                                                              LocaleKeys
                                                                  .show_results
                                                                  .tr(),
                                                            ),
                                                            onPressed: () async {
                                                              appRouter
                                                                  .maybePop();

                                                              // First, update the local filter data.
                                                              localFilterData = state
                                                                  .filterData
                                                                  .copyWith(
                                                                    specialistsIds:
                                                                        selectedSpecialistsIds,
                                                                  );

                                                              // Then, call the refresh method, and pass the local filter data to updateReservationGroup
                                                              easyRefreshController
                                                                  .callRefresh(
                                                                    force: true,
                                                                    scrollController:
                                                                        scrollController,
                                                                  );
                                                            },
                                                          ),
                                                        ),
                                                        kHorizontalSpace,

                                                        // Reset button
                                                        Expanded(
                                                          flex: 2,
                                                          child: ElevatedButton(
                                                            onPressed: () {
                                                              setState(() {
                                                                selectedSpecialistsIds =
                                                                    <String>[];
                                                              });
                                                            },
                                                            style:
                                                                kElevatedOutlinedButtonTheme,
                                                            child: Text(
                                                              LocaleKeys.reset
                                                                  .tr(),
                                                              style: elevatedButtonStyle
                                                                  ?.textStyle
                                                                  ?.resolve(
                                                                    WidgetState
                                                                        .values
                                                                        .toSet(),
                                                                  )
                                                                  ?.copyWith(
                                                                    color:
                                                                        kDarkWhiteColor500,
                                                                  ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                          ),
                                    );
                                  },
                                ),

                              // Service/package
                              FilterBox(
                                title:
                                    LocaleKeys.services_and_packages_slash.tr(),
                                isEnabled:
                                    filterData.servicesIds.isNotEmpty ||
                                    filterData.servicesPackageIds.isNotEmpty,
                                margin: filterBoxMargin,
                                onTap: () async {
                                  if (!isFunctionActionAccessible(
                                    action: FunctionAction.localAction,
                                  )) {
                                    return;
                                  }
                                  String searchQuery = '';
                                  final List<String> selectedService =
                                      filterData.servicesIds.toList();
                                  final List<String> selectedServicesPackages =
                                      filterData.servicesPackageIds.toList();
                                  final List<Service> availableServices =
                                      state.allServices;
                                  final List<ServicesPackage>
                                  availableServicesPackages =
                                      state.allServicesPackages;

                                  final PageController pageController =
                                      PageController();
                                  int pageIndex = 0;

                                  await CustomBottomSheet.show(
                                    context,
                                    height: size.height * 0.8,
                                    title:
                                        LocaleKeys.select_service_and_package
                                            .tr(),
                                    widget:
                                        (
                                          BuildContext sheetContext,
                                        ) => StatefulBuilder(
                                          builder: (
                                            BuildContext statefulContext,
                                            setState,
                                          ) {
                                            final List<Service>
                                            foundedServices = availableServices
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
                                                    builder:
                                                        (
                                                          BuildContext
                                                          statefulContext,
                                                          BoxConstraints
                                                          constraints,
                                                        ) => ToggleButtons(
                                                          isSelected: <bool>[
                                                            pageIndex == 0,
                                                            pageIndex == 1,
                                                          ],
                                                          constraints:
                                                              BoxConstraints.expand(
                                                                width:
                                                                    constraints
                                                                        .maxWidth *
                                                                    0.45,
                                                              ),
                                                          onPressed: (
                                                            int selected,
                                                          ) {
                                                            pageIndex =
                                                                selected;
                                                            searchQuery =
                                                                selected == 0
                                                                    ? ''
                                                                    : searchQuery;
                                                            pageController
                                                                .animateToPage(
                                                                  selected,
                                                                  duration:
                                                                      kThemeAnimationDuration,
                                                                  curve:
                                                                      Curves
                                                                          .easeInOut,
                                                                );
                                                          },
                                                          children: <Widget>[
                                                            ToggleOption(
                                                              isSelected:
                                                                  pageIndex ==
                                                                  0,
                                                              title:
                                                                  LocaleKeys
                                                                      .services
                                                                      .tr(),
                                                            ),
                                                            ToggleOption(
                                                              isSelected:
                                                                  pageIndex ==
                                                                  1,
                                                              title:
                                                                  LocaleKeys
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
                                                            color:
                                                                kDarkWhiteColor400,
                                                            fontSize: 17,
                                                          ),
                                                    ),
                                                    onChanged:
                                                        (String value) =>
                                                            setState(
                                                              () =>
                                                                  searchQuery =
                                                                      value,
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
                                                      controller:
                                                          pageController,
                                                      onPageChanged: (
                                                        int page,
                                                      ) {
                                                        setState(() {
                                                          pageIndex = page;
                                                          searchQuery =
                                                              page == 0
                                                                  ? ''
                                                                  : searchQuery;
                                                        });
                                                      },
                                                      children: <Widget>[
                                                        // Services
                                                        ListView(
                                                          children: <Widget>[
                                                            for (Service service
                                                                in foundedServices)
                                                              ServiceListTile(
                                                                service:
                                                                    service,
                                                                isSelected:
                                                                    selectedService
                                                                        .contains(
                                                                          service
                                                                              .id,
                                                                        ),
                                                                onTap:
                                                                    () => setState(
                                                                      () => selectedService.onSelect(
                                                                        service
                                                                            .id,
                                                                      ),
                                                                    ),
                                                              ),
                                                          ],
                                                        ),

                                                        // Services packages
                                                        ListView(
                                                          children: <Widget>[
                                                            for (ServicesPackage
                                                                servicePackage
                                                                in foundedServicesPackages)
                                                              ServiceListTile(
                                                                service:
                                                                    servicePackage,
                                                                isSelected: selectedServicesPackages
                                                                    .contains(
                                                                      servicePackage
                                                                          .id,
                                                                    ),
                                                                onTap:
                                                                    () => setState(
                                                                      () => selectedServicesPackages.onSelect(
                                                                        servicePackage
                                                                            .id,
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
                                                      LocaleKeys.show_results
                                                          .tr(),
                                                    ),
                                                    onPressed: () {
                                                      appRouter.maybePop();
                                                      // First, update the local filter data.
                                                      localFilterData =
                                                          filterData.copyWith(
                                                            servicesIds:
                                                                selectedService,
                                                            servicesPackageIds:
                                                                selectedServicesPackages,
                                                          );

                                                      // Then, call the refresh method, and pass the local filter data to updateReservationGroup
                                                      easyRefreshController
                                                          .callRefresh(
                                                            force: true,
                                                            scrollController:
                                                                scrollController,
                                                          );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Content
              Expanded(
                child: BlocBuilder<
                  ReservationManagementCubit,
                  ReservationManagementState
                >(
                  buildWhen:
                      (
                        ReservationManagementState previous,
                        ReservationManagementState current,
                      ) =>
                          previous.dailyReservations !=
                              current.dailyReservations ||
                          previous.requestStatus != current.requestStatus,
                  builder: (
                    BuildContext context,
                    ReservationManagementState state,
                  ) {
                    final Map<String, List<Reservation>> dailyReservations =
                        state.dailyReservations;

                    return EasyRefresh.builder(
                      controller: easyRefreshController,
                      refreshOnStart: true,
                      scrollController: scrollController,
                      resetAfterRefresh: true,
                      callRefreshOverOffset: 50,
                      scrollBehaviorBuilder:
                          (ScrollPhysics? physics) =>
                              const BouncingScrollBehavior(),
                      onRefresh: () async {
                        final bool isSuccess = await context
                            .read<ReservationManagementCubit>()
                            .updateReservationGroup(
                              filterData: localFilterData,
                            );

                        if (isSuccess) {
                          return IndicatorResult.success;
                        } else {
                          // Reset filter data from localFilterData to the state's filter data
                          localFilterData = state.filterData;

                          return IndicatorResult.fail;
                        }
                      },
                      onLoad: () async {
                        final bool isSuccess =
                            await context
                                .read<ReservationManagementCubit>()
                                .loadMoreReservations();

                        return isSuccess
                            ? IndicatorResult.success
                            : IndicatorResult.noMore;
                      },
                      header: ClassicHeader(
                        position: IndicatorPosition.locator,
                        showMessage: false,
                        safeArea: true,
                        clamping: false,
                        spacing: 0,
                        triggerOffset: 24,
                        textBuilder:
                            (
                              BuildContext context,
                              IndicatorState state,
                              String text,
                            ) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                text,
                                style: textTheme.titleMedium?.copyWith(
                                  color: kDarkWhiteColor500,
                                ),
                              ),
                            ),
                        dragText: LocaleKeys.pull_to_refresh.tr(),
                        armedText: LocaleKeys.drop_to_refresh.tr(),
                        readyText: LocaleKeys.refreshing.tr(),
                        processingText: LocaleKeys.refreshing.tr(),
                        processedText: LocaleKeys.refreshed_successfully.tr(),
                        failedText: LocaleKeys.failed_refreshed.tr(),
                        noMoreText: LocaleKeys.no_more_data.tr(),
                        messageText: LocaleKeys.loading.tr(),
                      ),
                      footer: ClassicFooter(
                        position: IndicatorPosition.locator,
                        triggerOffset: 50,
                        messageBuilder:
                            (
                              BuildContext context,
                              IndicatorState state,
                              String? text,
                              DateTime? lastUpdated,
                            ) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    text ?? '',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                  if (lastUpdated != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 5.0,
                                      ),
                                      child: Text(
                                        '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTime()}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: kGrayColor500,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        textBuilder:
                            (
                              BuildContext context,
                              IndicatorState state,
                              String text,
                            ) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                text,
                                style: textTheme.titleMedium?.copyWith(
                                  color: kDarkWhiteColor500,
                                ),
                              ),
                            ),
                        dragText: LocaleKeys.pull_to_refresh.tr(),
                        armedText: LocaleKeys.drop_to_refresh.tr(),
                        readyText: LocaleKeys.refreshing.tr(),
                        processingText: LocaleKeys.refreshing.tr(),
                        processedText: LocaleKeys.refreshed_successfully.tr(),
                        failedText: LocaleKeys.failed_refreshed.tr(),
                        noMoreText: LocaleKeys.no_more_data.tr(),
                        showMessage: false,
                      ),
                      childBuilder:
                          (
                            BuildContext context,
                            ScrollPhysics physics,
                          ) => CustomScrollView(
                            physics: physics,
                            controller: scrollController,
                            slivers: <Widget>[
                              const HeaderLocator.sliver(clearExtent: false),
                              ...dailyReservations.isEmpty
                                  ? <Widget>[
                                    state.requestStatus.isLoading
                                        ? ResponsiveSliverGridList(
                                          minItemWidth: kMinItemWidthRGL,
                                          maxItemsPerRow: kMaxItemsPerRowRGL,
                                          verticalGridMargin:
                                              kVerticalGridMargin,
                                          verticalGridSpacing:
                                              kVerticalGridSpacingRGL + 10,
                                          sliverChildBuilderDelegateOptions:
                                              kSliverChildBuilderDelegateOptionsRGL,
                                          horizontalGridMargin:
                                              kHorizontalGridSpacingRGL,
                                          children: List<Widget>.generate(
                                            10,
                                            (int i) =>
                                                const ReservationPurchaseShimmerCard(),
                                          ),
                                        )
                                        : SliverPadding(
                                          padding: EdgeInsets.fromLTRB(
                                            40,
                                            size.height * .2,
                                            40,
                                            0,
                                          ),
                                          sliver: SliverToBoxAdapter(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                // Image
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    10.0,
                                                  ),
                                                  child: Image.asset(
                                                    AppStrings.calenderImage,
                                                    width: 130,
                                                  ),
                                                ),

                                                // Title
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 6.0,
                                                      ),
                                                  child: Text(
                                                    LocaleKeys.the_reservations
                                                        .tr(),
                                                    style: textTheme
                                                        .headlineLarge
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                ),

                                                // Subtitle
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 4.0,
                                                      ),
                                                  child: Text(
                                                    LocaleKeys
                                                        .no_reservations_added_yet
                                                        .tr(),
                                                    textAlign: TextAlign.center,
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                          color: kGrayColor500,
                                                        ),
                                                  ),
                                                ),

                                                // Button to move to [NewReservationView]
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 20.0,
                                                      ),
                                                  child: ElevatedButton(
                                                    onPressed:
                                                        () async =>
                                                            isFunctionActionAccessible(
                                                                  action:
                                                                      FunctionAction
                                                                          .addReservation,
                                                                )
                                                                ? appRouter.push(
                                                                  NewReservationRoute(
                                                                    onReservationCreated:
                                                                        (
                                                                          Reservation
                                                                          value,
                                                                        ) =>
                                                                            context
                                                                                    .read<
                                                                                      ReservationManagementCubit
                                                                                    >()
                                                                                    .isClosed
                                                                                ? null
                                                                                : context
                                                                                    .read<
                                                                                      ReservationManagementCubit
                                                                                    >()
                                                                                    .addReservation(value),
                                                                  ),
                                                                )
                                                                : null,
                                                    child: Text(
                                                      LocaleKeys
                                                          .adding_reservation
                                                          .tr(),
                                                      style: textTheme
                                                          .titleLarge
                                                          ?.copyWith(
                                                            color: kWhiteColor,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                  ]
                                  : <Widget>[
                                    for (String dayIndex
                                        in dailyReservations.keys)
                                      SliverStickyHeader.builder(
                                        builder: (
                                          BuildContext context,
                                          SliverStickyHeaderState state,
                                        ) {
                                          final Reservation firstReservation =
                                              dailyReservations[dayIndex]!
                                                  .first;
                                          return Container(
                                            width: size.width,
                                            color: kPrimaryColor100,
                                            padding: const EdgeInsets.all(14),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: <Widget>[
                                                // Date
                                                Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    // Day name
                                                    Text(
                                                      firstReservation.startTime
                                                          .getDayName(
                                                            languageCode,
                                                          ),
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                    ),

                                                    // Date
                                                    RichText(
                                                      text: TextSpan(
                                                        style: textTheme
                                                            .bodyLarge
                                                            ?.copyWith(
                                                              color:
                                                                  kGrayColor500,
                                                            ),
                                                        children: <InlineSpan>[
                                                          // Hijri date
                                                          TextSpan(
                                                            text:
                                                                '${firstReservation.startTime.getHijriDate(languageCode)} ${LocaleKeys.hijri.tr()}',
                                                          ),

                                                          // Gregorian date
                                                          TextSpan(
                                                            text:
                                                                ' - ${firstReservation.startTime.formatDate()} ${LocaleKeys.gregorian.tr()}',
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),

                                                // Numbers of reservations in this day
                                                Text(
                                                  '(${dailyReservations[dayIndex]!.length})',
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        sliver: ResponsiveSliverGridList(
                                          minItemWidth: kMinItemWidthRGL,
                                          maxItemsPerRow: kMaxItemsPerRowRGL,
                                          verticalGridSpacing:
                                              kVerticalGridSpacingRGL,
                                          sliverChildBuilderDelegateOptions:
                                              kSliverChildBuilderDelegateOptionsRGL,
                                          verticalGridMargin:
                                              kVerticalGridMargin,
                                          horizontalGridMargin:
                                              kHorizontalGridSpacingRGL,
                                          children: List<Widget>.generate(
                                            dailyReservations[dayIndex]!.length,
                                            (int i) {
                                              final Reservation reservation =
                                                  dailyReservations[dayIndex]![i];
                                              final User specialist =
                                                  state.specialists
                                                      .firstWhereOrNull(
                                                        (User element) =>
                                                            element.id ==
                                                            reservation
                                                                .specialistId,
                                                      ) ??
                                                  state
                                                      .specialists
                                                      .firstOrNull ??
                                                  kNullUser;
                                              final User createdBy =
                                                  state.specialists
                                                      .firstWhereOrNull(
                                                        (User element) =>
                                                            element.id ==
                                                            reservation
                                                                .createdBy,
                                                      ) ??
                                                  state
                                                      .specialists
                                                      .firstOrNull ??
                                                  kNullUser;
                                              final List<Service> services =
                                                  reservation.services;
                                              final List<ServicesPackage>
                                              servicesPackages =
                                                  reservation.servicesPackage;
                                              return ReservationCard(
                                                reservation: reservation,
                                                specialist: specialist,
                                                services: services,
                                                servicesPackages:
                                                    servicesPackages,
                                                onPress:
                                                    () => appRouter.push(
                                                      ReservationDetailsRoute(
                                                        reservation:
                                                            dailyReservations[dayIndex]![i],
                                                        specialist: specialist,
                                                        createdBy: createdBy,
                                                        services: services,
                                                        servicesPackages:
                                                            servicesPackages,
                                                        onReservationUpdated:
                                                            (
                                                              Reservation value,
                                                            ) => context
                                                                .read<
                                                                  ReservationManagementCubit
                                                                >()
                                                                .updateReservation(
                                                                  value,
                                                                ),
                                                      ),
                                                    ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                  ],
                              if (dailyReservations.isNotEmpty)
                                const FooterLocator.sliver(clearExtent: false),
                            ],
                          ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
