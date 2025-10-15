import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/cubit/new_purchase_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/service_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/cubit/specialists_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/specialist_editing_view.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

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

class _NewSalonSetupSheetState extends State<NewSalonSetupSheet>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  final GlobalKey<AnimatedListState> _specialistListKey =
      GlobalKey<AnimatedListState>();
  final GlobalKey<AnimatedListState> _serviceListKey =
      GlobalKey<AnimatedListState>();
  final WidgetStatesController _backButtonStatesController =
      WidgetStatesController();
  final WidgetStatesController _nextButtonStatesController =
      WidgetStatesController();
  int _currentPage = 0;
  bool _hasAddedSpecialist = false;
  bool _hasAddedService = false;

  // Pulse animation for the Next/Complete button icon
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  // Lists to keep track of created specialists and services
  // final List<User> _createdSpecialists = <User>[];
  // final List<Service> _createdServices = <Service>[];
  late List<User> _createdSpecialists;
  late List<Service> _createdServices;

  @override
  void initState() {
    super.initState();
    _createdSpecialists = List<User>.from(widget.availableUsers ?? <dynamic>[]);
    _createdServices = List<Service>.from(
      widget.availableServices ?? <dynamic>[],
    );

    _hasAddedSpecialist = _createdSpecialists.isNotEmpty;
    _hasAddedService = _createdServices.isNotEmpty;

    // Initialize pulse controller (but don't start yet)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.06,
    ).chain(CurveTween(curve: Curves.easeInOut)).animate(_pulseController);

    // Initialize button states (after pulse controller exists)
    _updateButtonStates();

    if (_hasAddedSpecialist) {
      // Navigate to the next page if a specialist has been added
      WidgetsBinding.instance.addPostFrameCallback((_) => _nextPage());
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pageController.dispose();
    _backButtonStatesController.dispose();
    _nextButtonStatesController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
    _updateButtonStates();
  }

  void _updateButtonStates() {
    // Update back button state
    if (_currentPage > 0) {
      _backButtonStatesController.update(WidgetState.selected, true);
    } else {
      _backButtonStatesController.update(WidgetState.selected, false);
      _backButtonStatesController.update(WidgetState.disabled, true);
    }

    // Update next button state
    final bool canProceed =
        (_currentPage < 1 && _hasAddedSpecialist) ||
        (_currentPage == 1 && _hasAddedService);

    if (canProceed) {
      _nextButtonStatesController.update(WidgetState.selected, true);
      _nextButtonStatesController.update(WidgetState.disabled, false);
      // Start pulsing if not already animating
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _nextButtonStatesController.update(WidgetState.selected, false);
      _nextButtonStatesController.update(WidgetState.disabled, true);
      // Stop pulsing when disabled
      if (_pulseController.isAnimating) {
        _pulseController.reset();
      }
    }
  }

  void _onSpecialistAdded(User specialist) {
    setState(() {
      _hasAddedSpecialist = true;
      // Only add if not already present (by id)
      if (!_createdSpecialists.any((User u) => u.id == specialist.id)) {
        _createdSpecialists.add(specialist);
        final int index = _createdSpecialists.length - 1;
        _specialistListKey.currentState?.insertItem(index);
      }
    });

    _updateButtonStates();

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
        ..updateSetupProgress(isSpecialistsCompleted: true);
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
        final int index = _createdServices.length - 1;
        _serviceListKey.currentState?.insertItem(index);
      }
    });

    _updateButtonStates();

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
        ..updateSetupProgress(isServicesCompleted: true);
    }

    // Services Management cubit
    GetIt.I.getSafe<ServicesManagementCubit>()?.addNewService(service);

    // New reservation cubit
    final NewReservationCubit? newReservationCubit = GetIt.I
        .getSafe<NewReservationCubit>();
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        spacing: 16,
        children: <Widget>[
          // Header with progress indicator and navigation
          Column(
            spacing: 8,
            children: <Widget>[
              // Progress indicator
              PageViewDotIndicator(
                currentItem: _currentPage,
                count: 2,
                unselectedColor: kGrayColor.withAlpha(77),
                selectedColor: kPrimaryColor,
                duration: kAnimationDuration,
                boxShape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(8),
                size: const Size(22, 12),
                unselectedSize: const Size.square(12),
              ),

              // Navigation buttons with page title in between as small elevated buttons
              Row(
                spacing: 12,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  // Back button
                  Expanded(
                    child: AnimatedContainer(
                      duration: kAnimationDuration,
                      child: ElevatedButton(
                        statesController: _backButtonStatesController,
                        onPressed: _currentPage == 1
                            ? () => _pageController.previousPage(
                                duration: kAnimationDuration,
                                curve: Curves.easeInOut,
                              )
                            : null,
                        child: Row(
                          spacing: 4,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.arrow_back, size: 18),
                            Text(
                              _currentPage == 1
                                  ? LocaleKeys.specialists.tr()
                                  : LocaleKeys.back.tr().capitalizeFirst,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Page title
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: kPrimaryColor.withAlpha(77), // 30% opacity
                          width: 1,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: kAnimationDuration,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              final bool isNavigatingForward =
                                  _pageController.hasClients &&
                                  _pageController.page != null &&
                                  _pageController.page! < _currentPage;
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: isNavigatingForward
                                      ? const Offset(-0.8, 0.0)
                                      : const Offset(0.8, 0.0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              );
                            },
                        child: Column(
                          key: ValueKey(_currentPage),
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              _currentPage == 0
                                  ? LocaleKeys.specialists.tr()
                                  : LocaleKeys.services.tr(),
                              textAlign: TextAlign.center,
                              style: context.appTheme.textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: kPrimaryColor,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              LocaleKeys.step_of.tr(
                                namedArgs: <String, String>{
                                  'current': (_currentPage + 1).toString(),
                                  'total': '2',
                                },
                              ),
                              textAlign: TextAlign.center,
                              style: context.appTheme.textTheme.bodySmall
                                  ?.copyWith(
                                    color: kGrayColor500,
                                    fontSize: 10,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Next/Complete button with pulsing effect
                  Expanded(
                    child: ScaleTransition(
                      scale: _pulseAnimation,
                      child: ElevatedButton(
                        statesController: _nextButtonStatesController,
                        onPressed: _currentPage < 1 && _hasAddedSpecialist
                            ? () => _pageController.nextPage(
                                duration: kAnimationDuration,
                                curve: Curves.easeInOut,
                              )
                            : _currentPage == 1 && _hasAddedService
                            ? _completeSetup
                            : null,
                        child: Row(
                          spacing: 4,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              _currentPage == 0
                                  ? LocaleKeys.services.tr()
                                  : LocaleKeys.complete.tr().capitalizeFirst,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(
                              _currentPage == 1
                                  ? Icons.check_circle
                                  : Icons.arrow_forward,
                              size: 18,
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

          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              // physics: const NeverScrollableScrollPhysics(),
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

  Widget _buildSpecialistPage(List<User> createdSpecialists) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      // List of created specialists
      if (createdSpecialists.isNotEmpty)
        SizedBox(
          height: 30,
          child: AnimatedList(
            key: _specialistListKey,
            initialItemCount: createdSpecialists.length,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder:
                (BuildContext context, int index, Animation<double> animation) {
                  final User specialist = createdSpecialists[index];
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeInOut)),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: kPrimaryColor.withAlpha(25),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          specialist.name,
                          style: context.textTheme.labelLarge!.copyWith(
                            color: kPrimaryColor,
                          ),
                        ),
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
      // List of created services
      if (createdServices.isNotEmpty)
        SizedBox(
          height: 30,
          child: AnimatedList(
            key: _serviceListKey,
            initialItemCount: createdServices.length,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder:
                (BuildContext context, int index, Animation<double> animation) {
                  final Service service = createdServices[index];
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeInOut)),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: kPrimaryColor.withAlpha(25),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          service.name,
                          style: context.textTheme.labelLarge!.copyWith(
                            color: kPrimaryColor,
                          ),
                        ),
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
          existingServices: _createdServices,
        ),
      ),
    ],
  );
}
