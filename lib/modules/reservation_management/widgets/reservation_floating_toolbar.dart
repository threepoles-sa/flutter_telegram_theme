import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/m3_toolbar.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:get_it/get_it.dart';

class ReservationFloatingToolbar extends StatelessWidget {
  const ReservationFloatingToolbar({
    required this.fabKey,
    required this.easyRefreshController,
    required this.appRouter,
    required this.isFunctionActionAccessible,
    this.isPrimaryActionVisible = true,
    this.isNavBarVisible = false,
    this.toolbarIconSize = 24.0,
    this.toolbarActionPadding = const EdgeInsets.symmetric(
      vertical: 8,
      horizontal: 8,
    ),
    this.toolbarConstraints = const BoxConstraints(minHeight: 40, minWidth: 50),
    super.key,
  });

  final GlobalKey fabKey;
  final EasyRefreshController easyRefreshController;
  final StackRouter appRouter;
  final bool Function({FunctionAction action}) isFunctionActionAccessible;
  final double toolbarIconSize;
  final EdgeInsets toolbarActionPadding;
  final BoxConstraints toolbarConstraints;
  final bool isPrimaryActionVisible;
  final bool isNavBarVisible;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        ReservationManagementCubit,
        ReservationManagementState,
        Tuple4<ReservationViewMode, RequestStatus, bool, bool>
      >(
        selector: (ReservationManagementState s) => Tuple4(
          s.viewMode,
          s.calendarRequestStatus,
          s.showCalendarSuccess,
          s.isTimelineExpanded,
        ),
        builder:
            (
              BuildContext context,
              Tuple4<ReservationViewMode, RequestStatus, bool, bool> tuple,
            ) {
              final ReservationViewMode viewMode = tuple.value1;
              final RequestStatus calendarStatus = tuple.value2;
              final bool showCalendarSuccess = tuple.value3;
              final bool isTimelineExpanded = tuple.value4;
              final bool viewModeIsList = viewMode == ReservationViewMode.list;

              return SafeArea(
                child: M3FloatingToolbar(
                  // Keep a stable key so the toolbar instance persists across view mode changes
                  key: const ValueKey<String>('reservation_floating_toolbar'),
                  bottomPadding: viewModeIsList ? 0 : 14,
                  alignment: MainAxisAlignment.center,
                  slideDuration: const Duration(milliseconds: 400),
                  visible: isPrimaryActionVisible || !isNavBarVisible,
                  primaryVisible: isPrimaryActionVisible || !viewModeIsList,
                  primaryAction: FloatingActionButton(
                    key: fabKey,
                    backgroundColor: kBlackColor,
                    mini: true,
                    foregroundColor: kPrimaryColor,
                    onPressed:
                        isFunctionActionAccessible(
                          action: FunctionAction.addReservation,
                        )
                        ? () {
                            // Track add new appointment click
                            if (GetIt.I.isRegistered<EventSender>()) {
                              GetIt.I<EventSender>().addEvent(
                                AnalyticsEvent(
                                  ShareekEventTags.instance.scheduleNewAppointmentClicked,
                                ),
                              );
                            }
                            
                            appRouter.push(
                              NewReservationRoute(
                                onReservationCreated: (Reservation value) {
                                  final cubit = context
                                      .read<ReservationManagementCubit>();
                                  if (cubit.isClosed) return;
                                  cubit.upsertReservation(
                                    value,
                                    refreshAfter: true,
                                  );
                                },
                              ),
                            );
                          }
                        : null,
                    child: Icon(Icons.add, size: toolbarIconSize),
                  ),
                  actions: <M3ToolbarAction>[
                    M3ToolbarAction(
                      hide: viewModeIsList,
                      constraints: toolbarConstraints,
                      padding: toolbarActionPadding,
                      child: calendarStatus.isLoading
                          ? LoadingAnimationWidget.fourRotatingDots(
                              key: const ValueKey<String>(
                                'calendar_loading_indicator',
                              ),
                              color: kWhiteColor,
                              size: toolbarIconSize,
                            )
                          : showCalendarSuccess
                          ? Lottie.asset(
                              AppStrings.successV2Lottie,
                              key: const ValueKey<String>(
                                'calendar_loading_success',
                              ),
                              repeat: false,
                              frameRate: FrameRate.max,
                              width: toolbarIconSize,
                              height: toolbarIconSize,
                            )
                          : const Icon(
                              Icons.refresh,
                              key: ValueKey<String>('calendar_refresh_icon'),
                              size: 24,
                            ),
                      tooltip: '',
                      title: calendarStatus.isLoading
                          ? LocaleKeys.loading_short.tr()
                          : showCalendarSuccess
                          ? LocaleKeys.done.tr().capitalizeFirst
                          : LocaleKeys.refresh.tr(),
                      onTap: () {
                        if (viewMode == ReservationViewMode.list) {
                          easyRefreshController.callRefresh();
                        } else if (viewMode == ReservationViewMode.month) {
                          context
                              .read<ReservationManagementCubit>()
                              .setMonthPageIndex(
                                context
                                    .read<ReservationManagementCubit>()
                                    .state
                                    .monthPageIndex,
                                refreshImmediately: true,
                              );
                        } else if (viewMode == ReservationViewMode.threeDays) {
                          context
                              .read<ReservationManagementCubit>()
                              .setThreeDaysPageIndex(
                                context
                                    .read<ReservationManagementCubit>()
                                    .state
                                    .threeDaysPageIndex,
                                refreshImmediately: true,
                              );
                        }
                      },
                    ),

                    M3ToolbarAction(
                      hide: viewMode != ReservationViewMode.threeDays,
                      padding: toolbarActionPadding,
                      constraints: toolbarConstraints,
                      child: AnimatedRotation(
                        key: ValueKey<String>(
                          'timeline_expand_collapse_icon_$isTimelineExpanded',
                        ),
                        turns: isTimelineExpanded ? 0.5 : 0,
                        duration: kFastAnimationDuration,
                        child: Icon(
                          isTimelineExpanded ? Icons.compress : Icons.expand,
                          size: toolbarIconSize,
                        ),
                      ),
                      tooltip: isTimelineExpanded
                          ? LocaleKeys.collapse.tr()
                          : LocaleKeys.expand.tr(),
                      title: isTimelineExpanded
                          ? LocaleKeys.collapse.tr()
                          : LocaleKeys.expand.tr(),
                      onTap: () => context
                          .read<ReservationManagementCubit>()
                          .toggleTimelineExpanded(),
                    ),
                  ],
                ),
              );
            },
      );
}
