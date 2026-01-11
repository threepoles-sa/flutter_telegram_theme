import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_view.dart';
import 'package:salon_template/widgets/master_detail_scaffold.dart';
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
class ReservationManagementBaseView extends StatelessWidget {
  const ReservationManagementBaseView({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider<ReservationManagementCubit>(
        create: (BuildContext context) => _createCubit(),
        child: MasterDetailScaffold(
          listWidgetBuilder: (String? selectedId) =>
              ReservationManagementView(selectedReservationId: selectedId),
          showControlBars: true,
          borderRadius: 16.0,
        ),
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
}
