import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/cubit/new_purchase_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/cubit/service_editing_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/service_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/cubit/specialists_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/specialist_editing_view.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';

/// A setup sheet that guides new salon owners through creating specialists and services
/// when their salon is new and doesn't have these components yet.
class NewSalonSetupSheet extends StatefulWidget {
  /// Callback when specialists or services are added
  final VoidCallback? onSetupCompleted;

  final List<User>? availableUsers;
  final List<Service>? availableServices;

  const NewSalonSetupSheet({
    this.onSetupCompleted,
    this.availableUsers,
    this.availableServices,
    super.key,
  });

  @override
  State<NewSalonSetupSheet> createState() => _NewSalonSetupSheetState();
}

class _NewSalonSetupSheetState extends State<NewSalonSetupSheet> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _hasAddedSpecialist = false;
  bool _hasAddedService = false;

  // Lists to keep track of created specialists and services
  // final List<User> _createdSpecialists = <User>[];
  // final List<Service> _createdServices = <Service>[];
  late List<User> _createdSpecialists;
  late List<Service> _createdServices;

  @override
  void initState() {
    super.initState();
    _createdSpecialists = List<User>.from(widget.availableUsers ?? <dynamic>[]);
    _createdServices =
        List<Service>.from(widget.availableServices ?? <dynamic>[]);

    _hasAddedSpecialist = _createdSpecialists.isNotEmpty;
    _hasAddedService = _createdServices.isNotEmpty;

    if (_hasAddedSpecialist) {
      // Navigate to the next page if a specialist has been added
      WidgetsBinding.instance.addPostFrameCallback((_) => _nextPage());
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _onSpecialistAdded(User specialist) {
    setState(() {
      _hasAddedSpecialist = true;
      // Only add if not already present (by id)
      if (!_createdSpecialists.any((User u) => u.id == specialist.id)) {
        _createdSpecialists.add(specialist);
      }
    });

    // Update public controllers
    // Update setup status in `AppServices`
    final AppServices? appServices = GetIt.I.getSafe<AppServices>();

    if (appServices != null) {
      appServices
        ..updateSalon(
          GetIt.I<AppServices>().salon!.copyWith(
            specialists: <String>[
              ...appServices.salon?.specialists ?? <String>[],
              specialist.id ?? '',
            ],
          ),
        )
        ..updateSetupProgress(
          isSpecialistsCompleted: true,
        );
    }

    // New reservation cubit
    GetIt.I.getSafe<NewReservationCubit>()?.addSpecialist(specialist);

    // Specialists Management cubit
    GetIt.I.getSafe<SpecialistsManagementCubit>()?.addNewSpecialist(specialist);

    // New purchase cubit
    GetIt.I.getSafe<NewPurchaseCubit>()?.addUser(specialist);
  }

  void _onServiceAdded(Service service) {
    setState(() {
      _hasAddedService = true;
      // Only add if not already present (by id)
      if (!_createdServices.any((Service s) => s.id == service.id)) {
        _createdServices.add(service);
      }
    });

    // Update public controllers
    // Update setup status in `AppServices`
    final AppServices? appServices = GetIt.I.getSafe<AppServices>();
    if (appServices != null &&
        appServices.isAbleToCompleteSetupProcess &&
        !(appServices.salon?.hasServices ?? false)) {
      appServices
        ..updateSalon(
          GetIt.I<AppServices>().salon!.copyWith(
            services: <String>[
              ...appServices.salon?.services ?? <String>[],
              service.id,
            ],
          ),
        )
        ..updateSetupProgress(
          isServicesCompleted: true,
        );
    }

    // Services Management cubit
    GetIt.I.getSafe<ServicesManagementCubit>()?.addNewService(service);

    // New reservation cubit
    final NewReservationCubit? newReservationCubit =
        GetIt.I.getSafe<NewReservationCubit>();
    if (newReservationCubit != null) {
      newReservationCubit.addService(service);
    }
  }

  void _nextPage() {
    if (_currentPage < 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeSetup() {
    widget.onSetupCompleted?.call();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvoked: (bool didPop) async {
          if (didPop) {
            return;
          }
          // Centralized navigation logic
          if (_currentPage > 0) {
            // If on the second step, go back to the first step
            _pageController.animateToPage(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          } else {
            // Show confirmation dialog before allowing the user to exit
            final bool shouldPop = await _showExitConfirmationDialog(context);
            if (shouldPop && context.mounted) {
              Navigator.of(context).pop();
            }
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(16),
            ),
          ),
          child: Column(
            children: <Widget>[
              // Header with progress indicator and navigation
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: kWhiteColor200,
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    // Page indicators
                    Row(
                      spacing: 8,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        GestureDetector(
                          onTap: () => _pageController.animateToPage(
                            0,
                            duration: kTransitionDuration,
                            curve: Curves.easeInOut,
                          ),
                          child: _buildPageIndicator(
                              0, LocaleKeys.specialists.tr()),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: _currentPage > 0
                              ? kPrimaryColor
                              : kLightGrayColor,
                        ),
                        GestureDetector(
                          onTap: () => _pageController.animateToPage(
                            1,
                            duration: kTransitionDuration,
                            curve: Curves.easeInOut,
                          ),
                          child:
                              _buildPageIndicator(1, LocaleKeys.services.tr()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Navigation buttons in small boxes
                    Row(
                      spacing: 12,
                      children: <Widget>[
                        // Back button
                        if (_currentPage > 0)
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton(
                                onPressed: _previousPage,
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: kPrimaryColor, width: 1.5),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Row(
                                  spacing: 6,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.arrow_back,
                                      size: 16,
                                      color: kPrimaryColor,
                                    ),
                                    Text(
                                      LocaleKeys.previous.tr(),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: kPrimaryColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        // Next/Complete button
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: (_currentPage == 0
                                      ? _hasAddedSpecialist
                                      : _hasAddedService)
                                  ? (_currentPage == 0
                                      ? _nextPage
                                      : _completeSetup)
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: (_currentPage == 0
                                        ? _hasAddedSpecialist
                                        : _hasAddedService)
                                    ? kPrimaryColor
                                    : kGrayColor500,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Row(
                                spacing: 6,
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    _currentPage == 0
                                        ? LocaleKeys.next.tr()
                                        : LocaleKeys.complete.tr(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Icon(
                                    _currentPage == 0
                                        ? Icons.arrow_forward
                                        : Icons.check,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Page content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  children: <Widget>[
                    // Page 1: Specialists
                    _buildSpecialistPage(_createdSpecialists),

                    // Page 2: Services
                    _buildServicePage(_createdServices),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  /// Shows a confirmation dialog when user tries to exit the setup
  Future<bool> _showExitConfirmationDialog(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(LocaleKeys.alert.tr()),
          content: Text(LocaleKeys.setup_later.tr()),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(LocaleKeys.cancel.tr()),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(LocaleKeys.yes_exit.tr()),
            ),
          ],
        ),
      ) ??
      false;

  Widget _buildPageIndicator(int pageIndex, String label) {
    final bool isActive = _currentPage >= pageIndex;
    final bool isCompleted =
        pageIndex == 0 ? _hasAddedSpecialist : _hasAddedService;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isCompleted
            ? kPrimaryColor
            : isActive
                ? kPrimaryColor.withValues(alpha: 0.1)
                : kLightGrayColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive || isCompleted ? kPrimaryColor : kGrayColor,
          width: 1,
        ),
      ),
      child: Row(
        spacing: 6,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? Colors.white
                  : isActive
                      ? kPrimaryColor
                      : kGrayColor,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: kPrimaryColor,
                    )
                  : Text(
                      '${pageIndex + 1}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.white : kGrayColor500,
                      ),
                    ),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isCompleted
                  ? kWhiteColor
                  : isActive
                      ? kPrimaryColor
                      : kGrayColor500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialistPage(List<User> createdSpecialists) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Page title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              LocaleKeys.specialists.tr(),
              style: context.appTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // List of created specialists
          if (createdSpecialists.isNotEmpty)
            SizedBox(
              height: 30,
              child: ListView.builder(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: createdSpecialists.length,
                itemBuilder: (BuildContext context, int index) {
                  final User specialist = createdSpecialists[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Center(
                      child: Text(
                        specialist.name,
                        style: context.textTheme.labelLarge!
                            .copyWith(color: kWhiteColor),
                      ),
                    ),
                  );
                },
              ),
            ),

          // Specialist editing view
          Expanded(
            child: SpecialistEditingView(
              onSpecialistAdded: _onSpecialistAdded,
              isSetupFlow: true,
            ),
          ),
        ],
      );

  Widget _buildServicePage(List<Service> createdServices) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Page title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              LocaleKeys.the_services.tr(),
              style: context.appTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // List of created services
          if (createdServices.isNotEmpty)
            SizedBox(
              height: 30,
              child: ListView.builder(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: createdServices.length,
                itemBuilder: (BuildContext context, int index) {
                  final Service service = createdServices[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Center(
                      child: Text(
                        service.name,
                        style: context.textTheme.labelLarge!
                            .copyWith(color: kWhiteColor),
                      ),
                    ),
                  );
                },
              ),
            ),

          // Service editing view
          Expanded(
            child: ServiceEditingView(
              onServiceCreated: _onServiceAdded,
              isSetupFlow: true,
            ),
          ),
        ],
      );
}
