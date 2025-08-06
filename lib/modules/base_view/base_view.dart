import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/salon_setup_helper.dart';
import 'package:salon_template/helper/welcome_helper.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_state.dart';
import 'package:salon_template/modules/base_view/widgets/connectivity_banner.dart';
import 'package:salon_template/modules/base_view/widgets/salon_setup_banner.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';

@RoutePage()
class BaseView extends StatelessWidget {
  const BaseView({super.key});

  Future<void> routeToListsView(BuildContext context) async {
    // Navigate to the lists view
    // This will be handled by the TabsRouter in the app
    final TabsRouter? tabsRouter = GetIt.I.getSafe<TabsRouter>();
    tabsRouter?.globalRouterKey.currentContext?.appRouter.popUntilRoot();

    if (tabsRouter
            ?.globalRouterKey.currentContext?.appRouter.currentChild?.name ==
        NavigationBarRoute.name) {
      tabsRouter?.setActiveIndex(3);

      // Request focus on the lists view
      // This is necessary to ensure the view is focused when navigating
      final ListsCubit? listsCubit = GetIt.I.getSafe<ListsCubit>();
      if (listsCubit != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          listsCubit.scrollToIncompleteSetup();
        });
      } else {
        Future<void>.delayed(
          const Duration(milliseconds: 100),
          () => GetIt.I.getSafe<ListsCubit>()?.scrollToIncompleteSetup(),
        );
      }
    } else {
      final AppServices? appServices = GetIt.I.getSafe<AppServices>();
      List<Service>? availableServices;
      List<User>? availableUsers;
      final ApiBaseHelper apiBaseHelper =
          GetIt.I.getSafe<ApiBaseHelper>() ?? ApiBaseHelper.light(Dio());

      final ServicesRepository servicesRepository = ServicesRepository(
        salonId: appServices?.salon?.id ?? '',
        userId: appServices?.user?.id ?? '',
        apiBaseHelper: apiBaseHelper,
      );
      final UserRepository userRepository = UserRepository(
        salonId: appServices?.salon?.id ?? '',
        userId: appServices?.user?.id ?? '',
        apiBaseHelper: apiBaseHelper,
      );

      await Future.wait(<Future<Null>>[
        userRepository.getFilteredUsers(
          roles: <String>[UserRole.specialist.value, UserRole.supervisor.value],
          statuses: <String>[],
        ).then((Either<ApiException, List<User>> result) {
          availableUsers = result.getOrElse(() => <User>[]);
        }),
        servicesRepository
            .getAllServices(userPreferences: const UserPreferences())
            .then((Either<ApiException, List<Service>> result) {
          availableServices = result.getOrElse(() => <Service>[]);
        }),
      ]);

      SalonSetupHelper.showSetupRequiredInfoSheet(
        tabsRouter?.globalRouterKey.currentContext ?? context,
        availableServices: availableServices,
        availableUsers: availableUsers,
      );
    }
  }

  void _stopGreetingMessage(
    AppServices appServices,
    UserPreferences userPreferences,
  ) =>
      appServices.updateUserPreferences(
        userPreferences.copyWith(showGreetingMessage: false),
      );

  /// Shows welcome sheet for new users
  void _showWelcomeSheetIfNeeded(
    BuildContext context,
  ) {
    final AppServices? appServices = GetIt.I.getSafe<AppServices>();
    final UserSettingsCubit? userSettingsCubit =
        GetIt.I.getSafe<UserSettingsCubit>();

    if (appServices != null && userSettingsCubit != null) {
      final User? user = appServices.user;
      final Salon? salon = appServices.salon;

      // Check if we should show the welcome sheet
      if (user != null &&
          user.role.isAdmin &&
          appServices.salon?.isComplete == false &&
          userSettingsCubit.state.userPreferences.showGreetingMessage) {
        // Delay to ensure the navigation is complete
        Future<void>.delayed(
          const Duration(milliseconds: 500),
          () {
            if (context.mounted) {
              WelcomeHelper.showWelcomeSheet(
                context,
                user: user,
                salon: salon,
                onGetStarted: () {
                  // Navigate to the lists view after getting started
                  routeToListsView(context);
                  _stopGreetingMessage(
                    appServices,
                    userSettingsCubit.state.userPreferences,
                  );
                },
                onDismiss: () => _stopGreetingMessage(
                  appServices,
                  userSettingsCubit.state.userPreferences,
                ),
              );
            }
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light,
        statusBarColor: kPrimaryColor,
      ),
      child: BlocProvider<BaseViewCubit>(
        create: (_) {
          final BaseViewCubit cubit = BaseViewCubit();

          // Register the cubit in GetIt for later use
          if (GetIt.I.isRegistered<BaseViewCubit>()) {
            GetIt.I.unregister<BaseViewCubit>();
          }
          GetIt.I.registerSingleton<BaseViewCubit>(cubit);
          Future<void>.delayed(const Duration(milliseconds: 100), () {
            _showWelcomeSheetIfNeeded(context);
          });

          return cubit;
        },
        child: PopScope(
          canPop: false,
          onPopInvoked: (bool value) {
            try {
              CustomBottomSheet.show(
                context,
                title: LocaleKeys.exit_app.tr(),
                height: 220,
                widget: (BuildContext sheetContext) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      LocaleKeys.do_want_really_exit.tr(),
                      style: textTheme.titleLarge,
                      softWrap: true,
                      maxLines: 4,
                    ),
                    SafeArea(
                      top: false,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kRedColor,
                                foregroundColor: kWhiteColor,
                                side: BorderSide.none,
                              ),
                              onPressed: () {
                                appRouter.maybePop();
                                SystemChannels.platform
                                    .invokeMethod('SystemNavigator.pop');
                              },
                              child: Text(LocaleKeys.yes_exit.tr()),
                            ),
                          ),
                          kHorizontalSpace,
                          Expanded(
                            child: ElevatedButton(
                              style: kElevatedOutlinedButtonTheme,
                              onPressed: () => appRouter.maybePop(),
                              child: Text(LocaleKeys.cancel.tr()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            } catch (e, s) {
              logger.e(
                'Error showing exit confirmation dialog: $e',
                stackTrace: s,
              );
            }
          },
          child: Scaffold(
            body: Stack(
              children: <Widget>[
                Column(
                  children: <Widget>[
                    // Connectivity Banner
                    BlocBuilder<BaseViewCubit, BaseViewState>(
                      buildWhen: (
                        BaseViewState previous,
                        BaseViewState current,
                      ) =>
                          previous.showConnectivityBanner !=
                              current.showConnectivityBanner ||
                          previous.isConnected != current.isConnected ||
                          previous.connectivityDisplayMode !=
                              current.connectivityDisplayMode ||
                          previous.showOnlineToast != current.showOnlineToast,
                      builder: (BuildContext context, BaseViewState state) {
                        final bool showBanner =
                            !state.isConnected && state.showConnectivityBanner;
                        return AnimatedSize(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                          alignment: Alignment.topCenter,
                          child: showBanner &&
                                  state.connectivityDisplayMode ==
                                      ConnectivityDisplayMode.banner
                              ? AnimatedContainer(
                                  duration: const Duration(milliseconds: 400),
                                  color: kPrimaryColor,
                                  child: SafeArea(
                                    bottom: false,
                                    maintainBottomViewPadding: true,
                                    child: InkWell(
                                      onTap: () => context
                                          .read<BaseViewCubit>()
                                          .toggleConnectivityDisplayMode(),
                                      child: ConnectivityBanner(
                                        key: ValueKey<String>(
                                          'banner_${state.isConnected}',
                                        ),
                                        isConnected: state.isConnected,
                                        displayMode:
                                            ConnectivityDisplayMode.banner,
                                        showOnlineToast: state.showOnlineToast,
                                        onToggleMode: () => context
                                            .read<BaseViewCubit>()
                                            .toggleConnectivityDisplayMode(),
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox(
                                  key: ValueKey<String>('empty'),
                                  height: 0,
                                  width: double.maxFinite,
                                ),
                        );
                      },
                    ),

                    // Salon Setup Banner
                    BlocBuilder<BaseViewCubit, BaseViewState>(
                      buildWhen:
                          (BaseViewState previous, BaseViewState current) =>
                              previous.showSalonSetupBanner !=
                              current.showSalonSetupBanner,
                      builder: (BuildContext context, BaseViewState state) =>
                          AnimatedSize(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topCenter,
                        child: state.showSalonSetupBanner
                            ? SalonSetupBanner(
                                onTap: () => routeToListsView(context),
                                onDismiss: () => context
                                    .read<BaseViewCubit>()
                                    .hideSalonSetupBanner(),
                              )
                            : const SizedBox(
                                height: 0,
                                width: double.maxFinite,
                              ),
                      ),
                    ),

                    // // Environment banner
                    // if (kDebugMode)
                    //   BlocBuilder<BaseViewCubit, BaseViewState>(
                    //     builder: (BuildContext context, BaseViewState state) =>
                    //         Material(
                    //       child: SafeArea(
                    //         bottom: false,
                    //         top: state.isConnected,
                    //         child: Container(
                    //           padding: const EdgeInsets.all(4.0),
                    //           color: flavor == Flavor.dev
                    //               ? Colors.red
                    //               : flavor == Flavor.staging
                    //                   ? Colors.blue
                    //                   : Colors.green,
                    //           child: Center(
                    //             child: Text(
                    //               flavor.name.toUpperCase(),
                    //               style: const TextStyle(
                    //                 color: Colors.white,
                    //                 fontWeight: FontWeight.bold,
                    //               ),
                    //             ),
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //   ),

                    // Main content area
                    const Expanded(
                      child: AutoRouter(),
                    ),
                  ],
                ),

                // Connectivity Banner
                BlocBuilder<BaseViewCubit, BaseViewState>(
                  buildWhen: (BaseViewState previous, BaseViewState current) =>
                      previous.showConnectivityBanner !=
                          current.showConnectivityBanner ||
                      previous.isConnected != current.isConnected ||
                      previous.connectivityDisplayMode !=
                          current.connectivityDisplayMode ||
                      previous.showOnlineToast != current.showOnlineToast,
                  builder: (BuildContext context, BaseViewState state) {
                    if (state.showConnectivityBanner &&
                        ((state.isConnected && state.showOnlineToast) ||
                            (!state.isConnected &&
                                state.connectivityDisplayMode ==
                                    ConnectivityDisplayMode.toast))) {
                      return Positioned(
                        top: MediaQuery.of(context).padding.top + 16,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          opacity: 1.0,
                          duration: const Duration(milliseconds: 400),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: ConnectivityBanner(
                              key: ValueKey<String>(
                                'toast_${state.isConnected}',
                              ),
                              isConnected: state.isConnected,
                              displayMode: ConnectivityDisplayMode.toast,
                              showOnlineToast: state.showOnlineToast,
                              onToggleMode: () => context
                                  .read<BaseViewCubit>()
                                  .toggleConnectivityDisplayMode(),
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
