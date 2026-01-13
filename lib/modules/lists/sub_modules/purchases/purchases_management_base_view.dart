import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/cubit/purchases_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_management_view.dart';
import 'package:salon_template/widgets/master_detail_scaffold.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

/// Base view for the Purchases Management module.
///
/// This is a thin wrapper that:
/// 1. Provides the [PurchasesManagementCubit] to persist state across layouts
/// 2. Uses [MasterDetailScaffold] for responsive split-view layout
///
/// Following the "Gold Standard" Master-Detail pattern:
/// - Desktop: Sidebar with list + AutoRouter for details
/// - Mobile: AutoRouter handles standard stack navigation
@RoutePage()
class PurchasesManagementBaseView extends StatelessWidget {
  const PurchasesManagementBaseView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<PurchasesManagementCubit>(
    create: (BuildContext context) => _createCubit(),
    child: MasterDetailScaffold(
      listWidgetBuilder: (String? selectedId) =>
          PurchasesManagementView(selectedPurchaseId: selectedId),
      showControlBars: true,
      borderRadius: 16.0,
    ),
  );

  PurchasesManagementCubit _createCubit() {
    final AppServices appServices = GetIt.I<AppServices>();
    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
    final Salon salon = appServices.salon ?? kNullSalon;
    final User user = appServices.user ?? kNullUser;

    final PurchasesManagementCubit cubit = PurchasesManagementCubit(
      PurchasesRepository(
        apiBaseHelper: apiBaseHelper,
        salonId: salon.id ?? '0',
        userId: user.id ?? '0',
      ),
      UserRepository(
        apiBaseHelper: apiBaseHelper,
        salonId: salon.id ?? '0',
        userId: user.id ?? '0',
      ),
      user,
    );

    cubit.init();
    return cubit;
  }
}
