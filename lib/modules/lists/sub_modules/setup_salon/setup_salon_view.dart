import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/cubit/setup_salon_cubit.dart';
import 'package:salon_template/routes/app_router.dart';

/// The view to setup the salon.
/// The user will be able to setup the specialists, services, and working hours.
///
/// If the setup is not completed will return false, otherwise will return true.
@RoutePage()
class SetupSalonView extends StatelessWidget {
  /// Callback to be called when the setup is completed.
  /// The parameters are:
  /// - [isSpecialistDone]: If the specialists setup is done.
  /// - [isServicesDone]: If the services setup is done.
  /// - [isOpeningHoursDone]: If the working hours setup is done.
  final Function(
    bool isSpecialistDone,
    bool isServicesDone,
    bool isOpeningHoursDone,
  )? onSetupCompleted;

  const SetupSalonView({this.onSetupCompleted, super.key});

  Widget getRowItem({
    required Function() onTap,
    required String title,
    required TextStyle textStyle,
    required bool isDone,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            width: double.infinity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsetsDirectional.only(
                    end: 8,
                  ),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: kTransparent,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(
                        color: isDone ? kPrimaryColor : kDarkWhiteColor400,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Icon(
                    Icons.check,
                    size: 16,
                    color: isDone ? kPrimaryColor : kTransparent,
                  ),
                ),
                Text(
                  title,
                  textAlign: TextAlign.right,
                  style: textStyle,
                  // textStyle.copyWith(
                  //   decoration: isDone
                  //       ? TextDecoration.lineThrough
                  //       : TextDecoration.none,
                  // ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: kDarkWhiteColor400,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final AppServices appServices = GetIt.I<AppServices>();
    final StackRouter appRouter = context.appRouter;
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    const EdgeInsetsGeometry scaffoldPadding = kScaffoldPadding;
    final TextStyle titleStyle =
        textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w400);
    SetupSalonHelper? setupSalonHelper;

    if (GetIt.I.isRegistered<SetupSalonHelper>()) {
      setupSalonHelper = GetIt.I.get<SetupSalonHelper>();
    }

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.complete_your_data.tr(),
          ),
        ),
        body: BlocProvider<SetupSalonCubit>(
          create: (BuildContext context) => SetupSalonCubit(
            isSpecialistDone: !(setupSalonHelper?.startSpecialistSetup ?? true),
            isServicesDone: !(setupSalonHelper?.startServicesSetup ?? true),
            isWorkingHoursDone:
                !(setupSalonHelper?.startOpeningHoursSetup ?? true),
          ),
          child: BlocBuilder<SetupSalonCubit, SetupSalonState>(
            builder: (BuildContext context, SetupSalonState state) {
              final double progressPercentage = state.progressPercentage;

              return PopScope(
                canPop: true,
                onPopInvoked: (bool value) =>
                    appRouter.maybePop(progressPercentage == 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Page description.
                    Padding(
                      padding: scaffoldPadding,
                      child: Text(
                        LocaleKeys.complete_your_data_to_improve_your_experience
                            .tr(),
                        maxLines: 3,
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                      ),
                    ),

                    // Progress bar.
                    Padding(
                      padding: scaffoldPadding,
                      child: Row(
                        children: <Widget>[
                          // Percentage text
                          Text(
                            '${(progressPercentage / 3 * 100).toStringAsFixed(0)}%',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          kHorizontalSpace,

                          Expanded(
                            child: LinearProgressIndicator(
                              backgroundColor: kWhiteColor,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                kPrimaryColor,
                              ),
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(100),
                              value: progressPercentage / 3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Lists of setup items.
                    //  - Specialists
                    //  - Services
                    //  - Working hours
                    Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: const BoxDecoration(color: Colors.white),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          // Specialists management
                          getRowItem(
                            onTap: () async => appRouter.push(
                              SpecialistsManagementRoute(
                                isSetup: true,
                                onSpecialistAdded: () {
                                  context
                                      .read<SetupSalonCubit>()
                                      .changeSpecialistDone(true);
                                  onSetupCompleted?.call(
                                    true,
                                    state.isServicesDone,
                                    state.isWorkingHoursDone,
                                  );
                                },
                              ),
                            ),
                            title: LocaleKeys.specialists.tr(),
                            textStyle: titleStyle,
                            isDone: state.isSpecialistDone,
                          ),

                          // Services management
                          getRowItem(
                            onTap: () async => appRouter.push(
                              ServicesManagementRoute(
                                onServicesChanged: () {
                                  context
                                      .read<SetupSalonCubit>()
                                      .changeServicesDone(true);
                                  onSetupCompleted?.call(
                                    state.isSpecialistDone,
                                    true,
                                    state.isWorkingHoursDone,
                                  );
                                },
                              ),
                            ),
                            title: LocaleKeys.services_and_packages.tr(),
                            textStyle: titleStyle,
                            isDone: state.isServicesDone,
                          ),

                          // Opening hours
                          getRowItem(
                            onTap: () async => appRouter.push(
                              OpeningHoursRoute(
                                onWeekDaysChanged: (List<WeekDay> weekDays) {
                                  context
                                      .read<SetupSalonCubit>()
                                      .changeWorkingHoursDone(true);

                                  onSetupCompleted?.call(
                                    state.isSpecialistDone,
                                    state.isServicesDone,
                                    true,
                                  );
                                },
                              ),
                            ),
                            title: LocaleKeys.opening_hours.tr(),
                            textStyle: titleStyle,
                            isDone: state.isWorkingHoursDone,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
