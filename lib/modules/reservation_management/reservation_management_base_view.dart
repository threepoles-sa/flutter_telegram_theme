import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/heavy_scroll_physics.dart';
import 'package:salon_template/modules/client_management/client_management_view.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/modules/client_management/cubit/client_management_cubit.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_view.dart';
import 'package:salon_template/widgets/master_detail_scaffold.dart';
import 'package:salon_template/widgets/underline_tab.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

/// Base view for the Reservation Management module.
///
/// This is a thin wrapper that:
/// 1. Provides the [ReservationManagementCubit] to persist state across layouts
/// 2. Uses [MasterDetailScaffold] for responsive split-view layout
///
/// Following the "Gold Standard" Master-Detail pattern:
/// - Desktop: Sidebar with list + AutoRouter for details
/// - Mobile: AutoRouter handles standard stack navigation
@RoutePage()
class ReservationManagementBaseView extends StatefulWidget {
  const ReservationManagementBaseView({super.key});

  @override
  State<ReservationManagementBaseView> createState() =>
      _ReservationManagementBaseViewState();
}

class _ReservationManagementBaseViewState
    extends State<ReservationManagementBaseView>
    with SingleTickerProviderStateMixin {
  int _managementTabIndex = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _managementTabIndex,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _managementTabIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Allow system pop only when we're on the first tab. When not on the
    // first tab, intercept the pop and switch to tab 0 instead.
    canPop: _managementTabIndex == 0,
    onPopInvoked: (bool didPop) {
      if (_managementTabIndex != 0) {
        setState(() {
          _managementTabIndex = 0;
          _tabController.animateTo(0);
        });
      }
    },
    child: MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ReservationManagementCubit>(
          create: (BuildContext context) => _createCubit(),
        ),
        BlocProvider<ClientManagementCubit>(
          create: (BuildContext context) => _createClientCubit(),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Builder(
          builder: (BuildContext context) => Column(
            children: <Widget>[
              _buildManagementTabs(context),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const HeavyScrollPhysics(),
                  children: <Widget>[
                    // On mobile we want to show the list view directly (AutoRouter
                    // returns the routed child there which can result in the
                    // reservation detail being shown for both tabs). For large
                    // screens keep the MasterDetailScaffold behavior.
                    Builder(
                      builder: (BuildContext context) {
                        if (context.isMobile) {
                          return const ReservationManagementView(
                            selectedReservationId: null,
                          );
                        }

                        return MasterDetailScaffold(
                          listWidgetBuilder: (String? selectedId) =>
                              ReservationManagementView(
                                selectedReservationId: selectedId,
                              ),
                          showControlBars: true,
                          borderRadius: 16.0,
                        );
                      },
                    ),

                    Builder(
                      builder: (BuildContext context) {
                        if (context.isMobile) {
                          return const ClientManagementView();
                        }

                        return MasterDetailScaffold(
                          listWidgetBuilder: (String? selectedId) =>
                              ClientManagementView(
                                selectedClientId: selectedId,
                              ),
                          showControlBars: true,
                          borderRadius: 16.0,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildManagementTabs(BuildContext context) => UnderlineTabs(
    controller: _tabController,
    tabs: <String>[LocaleKeys.the_reservations.tr(), LocaleKeys.clients.tr()],
    onTap: (int index) {
      setState(() {
        _managementTabIndex = index;
      });
      // ensure controller moves to the tapped index as well
      if (_tabController.index != index) _tabController.animateTo(index);
    },
  );

  ReservationManagementCubit _createCubit() {
    final AppServices appServices = GetIt.I<AppServices>();
    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
    final Salon salon = appServices.salon ?? kNullSalon;
    final User user = appServices.user ?? kNullUser;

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
      PosRepository(apiBaseHelper: apiBaseHelper),
      appServices,
      currentUser: user,
    );

    // Register the cubit with GetIt (mimicking original behavior)
    if (!GetIt.I.isRegistered<ReservationManagementCubit>()) {
      GetIt.I.registerSingleton(cubit);

      // If NavigationCubit is already available, trigger a no-op state change
      // to force a rebuild of NavigationBarView so it can pick up the newly
      // registered ReservationManagementCubit.
      if (GetIt.I.isRegistered<NavigationCubit>()) {
        final NavigationCubit nav = GetIt.I<NavigationCubit>();
        nav.changePage(nav.state.currentPage);
      }
    }
    cubit.init();

    return cubit;
  }

  ClientManagementCubit _createClientCubit() {
    final AppServices appServices = GetIt.I<AppServices>();
    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
    final Salon salon = appServices.salon ?? kNullSalon;
    final User user = appServices.user ?? kNullUser;

    return ClientManagementCubit(
      ReservationRepository(
        apiBaseHelper: apiBaseHelper,
        salonId: salon.id,
        userId: user.id ?? '0',
      ),
    );
  }
}
