import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/heavy_scroll_physics.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/cubit/purchases_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/purchases_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/suppliers/cubit/supplier_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/suppliers/supplier_management_view.dart';
import 'package:salon_template/widgets/master_detail_scaffold.dart';
import 'package:salon_template/widgets/underline_tab.dart';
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
class PurchasesManagementBaseView extends StatefulWidget {
  const PurchasesManagementBaseView({super.key});

  @override
  State<PurchasesManagementBaseView> createState() =>
      _PurchasesManagementBaseViewState();
}

class _PurchasesManagementBaseViewState
    extends State<PurchasesManagementBaseView>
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
    canPop: _managementTabIndex == 0,
    onPopInvokedWithResult: (bool didPop, Object? result) {
      if (_managementTabIndex != 0) {
        setState(() {
          _managementTabIndex = 0;
          _tabController.animateTo(0);
        });
      }
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: BlocProvider<PurchasesManagementCubit>(
        create: (BuildContext context) => _createPurchasesCubit(),
        child: BlocProvider<SupplierManagementCubit>(
          create: (BuildContext context) => _createSupplierCubit(),
          child: Column(
            children: <Widget>[
              _buildManagementTabs(context),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const HeavyScrollPhysics(),
                  children: <Widget>[
                    Builder(
                      builder: (BuildContext context) {
                        if (context.isMobile) {
                          return const PurchasesManagementView(
                            selectedPurchaseId: null,
                          );
                        }

                        return MasterDetailScaffold(
                          listWidgetBuilder: (String? selectedId) =>
                              PurchasesManagementView(
                                selectedPurchaseId: selectedId,
                              ),
                          showControlBars: true,
                          borderRadius: 16.0,
                        );
                      },
                    ),
                    Builder(
                      builder: (BuildContext context) {
                        if (context.isMobile) {
                          return const SupplierManagementView();
                        }

                        return MasterDetailScaffold(
                          listWidgetBuilder: (String? selectedId) =>
                              const SupplierManagementView(),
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
    tabs: <String>[LocaleKeys.purchases.tr(), LocaleKeys.the_supplier.tr()],
    onTap: (int index) {
      setState(() {
        _managementTabIndex = index;
      });
      if (_tabController.index != index) _tabController.animateTo(index);
    },
  );

  PurchasesManagementCubit _createPurchasesCubit() {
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

  SupplierManagementCubit _createSupplierCubit() {
    final AppServices appServices = GetIt.I<AppServices>();
    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
    final Salon salon = appServices.salon ?? kNullSalon;
    final User user = appServices.user ?? kNullUser;

    final SupplierManagementCubit cubit = SupplierManagementCubit(
      PurchasesRepository(
        apiBaseHelper: apiBaseHelper,
        salonId: salon.id ?? '0',
        userId: user.id ?? '0',
      ),
    );

    cubit.init();
    return cubit;
  }
}
