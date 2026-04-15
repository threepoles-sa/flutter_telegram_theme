import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/salon_setup_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/cubit/new_purchase_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/service_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/cubit/specialists_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/specialist_editing_view.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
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
  final bool isServiceFirst;

  const NewSalonSetupSheet({
    this.onSetupCompleted,
    this.availableUsers,
    this.availableServices,
    this.isServiceFirst = false,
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

  // Track if we're on preview pages - no longer needed as preview is in PageView
  // bool _isOnSpecialistPreview = false;
  // bool _isOnServicePreview = false;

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

    if (widget.isServiceFirst) {
      if (_hasAddedService) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _goToPage(2));
      }
    } else {
      if (_hasAddedSpecialist) {
        // Navigate to the next page if a specialist has been added
        WidgetsBinding.instance.addPostFrameCallback((_) => _goToPage(2));
      }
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

    // Update next button state for 4-page structure
    // Page 1 (specialist preview) and Page 3 (service preview) should enable the button
    final bool firstModuleDone = widget.isServiceFirst
        ? _hasAddedService
        : _hasAddedSpecialist;
    final bool secondModuleDone = widget.isServiceFirst
        ? _hasAddedSpecialist
        : _hasAddedService;

    final bool canProceed =
        (_currentPage == 1 && firstModuleDone) ||
        (_currentPage == 3 && secondModuleDone);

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

    // Navigate to specialist preview page
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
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

    // Navigate to service preview page
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _completeSetup() {
    widget.onSetupCompleted?.call();

    // Capture the context before async operations
    // Use the root navigator's context for showing the next sheet so it
    // remains valid after this sheet is popped. Capture it before popping.
    final BuildContext rootContext = Navigator.of(
      context,
      rootNavigator: true,
    ).context;

    // Close the current setup sheet first
    Navigator.of(context).pop();

    // Show working hours setup sheet after a short delay to allow the
    // current sheet to close first. Use the root context which stays mounted.
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (rootContext.mounted) {
        SalonSetupHelper.showSetupWorkingHoursSheet(
          rootContext,
          onSetupNow: () {
            // Navigate to the opening hours view using the root context's router
            if (rootContext.mounted) {
              rootContext.router.push(OpeningHoursRoute());
            }
          },
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvoked: (bool didPop) async {
      if (didPop) {
        return;
      }
      if (_currentPage > 0) {
        _previousPage();
      } else {
        final bool shouldPop = await _showExitConfirmationDialog(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      }
    },
    child: Container(
      decoration: BoxDecoration(
        color: context.appColors.surfaceSheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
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
                currentItem:
                    _currentPage ~/ 2,
                count: 2,
                unselectedColor: context.appColors.dragHandleMuted,
                selectedColor: context.appColors.primary,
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
                    child: _currentPage > 0
                        ? AnimatedContainer(
                            duration: kAnimationDuration,
                            child: ElevatedButton(
                              statesController: _backButtonStatesController,
                              onPressed: _currentPage > 0
                                  ? _previousPage
                                  : null,
                              child: Row(
                                spacing: 4,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(Icons.arrow_back, size: 18),
                                  Text(
                                    _currentPage > 0
                                        ? LocaleKeys.back.tr().capitalizeFirst
                                        : LocaleKeys.back.tr().capitalizeFirst,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : kEmptyWidget,
                  ),

                  // Page title
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.primaryContainerMuted,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: context.appColors.primaryOutlineMedium,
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
                              _currentPage <= 1
                                  ? (widget.isServiceFirst
                                        ? LocaleKeys.services.tr()
                                        : LocaleKeys.team.tr())
                                  : (widget.isServiceFirst
                                        ? LocaleKeys.team.tr()
                                        : LocaleKeys.services.tr()),
                              textAlign: TextAlign.center,
                              style: context.appTheme.textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: context.appColors.primary,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              LocaleKeys.step_of.tr(
                                namedArgs: <String, String>{
                                  'current': ((_currentPage ~/ 2) + 1)
                                      .toString(),
                                  'total': '2',
                                },
                              ),
                              textAlign: TextAlign.center,
                              style: context.appTheme.textTheme.bodySmall
                                  ?.copyWith(
                                    color: context.appColors.onSurfaceVariant,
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.appColors.onSurface,
                          foregroundColor: context.appColors.surface,
                        ),
                        onPressed:
                            (_currentPage < 2 &&
                                (widget.isServiceFirst
                                    ? _hasAddedService
                                    : _hasAddedSpecialist))
                            ? _nextPage
                            : (_currentPage < 4 &&
                                  (widget.isServiceFirst
                                      ? _hasAddedSpecialist
                                      : _hasAddedService))
                            ? _completeSetup
                            : (){},
                        child: Row(
                          spacing: 4,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              _currentPage == 1
                                  ? (widget.isServiceFirst
                                        ? LocaleKeys.team.tr()
                                        : LocaleKeys.services.tr())
                                  : LocaleKeys.complete.tr().capitalizeFirst,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(
                              _currentPage == 3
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
              physics: const NeverScrollableScrollPhysics(),
              children: widget.isServiceFirst
                  ? <Widget>[
                      // Page 0: Service editing
                      _buildServicePage(_createdServices),

                      // Page 1: Service preview
                      _buildServicePreviewPage(_createdServices),

                      // Page 2: Specialist editing
                      _buildSpecialistPage(_createdSpecialists),

                      // Page 3: Specialist preview
                      _buildSpecialistPreviewPage(_createdSpecialists),
                    ]
                  : <Widget>[
                      // Page 0: Specialist editing
                      _buildSpecialistPage(_createdSpecialists),

                      // Page 1: Specialist preview
                      _buildSpecialistPreviewPage(_createdSpecialists),

                      // Page 2: Service editing
                      _buildServicePage(_createdServices),

                      // Page 3: Service preview
                      _buildServicePreviewPage(_createdServices),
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
                        color: context.appColors.primaryContainerMuted,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: context.appColors.primaryContainerMuted,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          specialist.name,
                          style: context.textTheme.labelLarge!.copyWith(
                            color: context.appColors.primary,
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
                        color: context.appColors.primaryContainerMuted,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: context.appColors.primaryContainerMuted,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          service.name,
                          style: context.textTheme.labelLarge!.copyWith(
                            color: context.appColors.primary,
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

  Widget _buildSpecialistPreviewPage(List<User> createdSpecialists) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Success icon and title
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.appColors.successIndicatorContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.successIndicatorContainerHigh,
                ),
                child: Icon(
                  Icons.check_circle,
                  size: 32,
                  color: context.appColors.statusSuccess,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                LocaleKeys.specialist_added_successfully.tr(),
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.appColors.onSurfaceSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${createdSpecialists.length} ${LocaleKeys.specialists.tr()}',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.appColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // List of created specialists
        Expanded(
          child: ListView.separated(
            itemCount: createdSpecialists.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) {
              final User specialist = createdSpecialists[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.appColors.surfaceSheet,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.appColors.cardBorderSubtle,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.appColors.primaryContainerMuted,
                      ),
                      child: Icon(
                        Icons.person,
                        color: context.appColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            specialist.name,
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: context.appColors.onSurfaceSecondary,
                            ),
                          ),
                          if (specialist.email?.isNotEmpty ?? false)
                            Text(
                              specialist.email!,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.appColors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.check_circle,
                      color: context.appColors.statusSuccess,
                      size: 24,
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // Buttons
        Row(
          spacing: 12,
          children: <Widget>[
            // Add another specialist button
            Expanded(
              child: OutlinedButton(
                onPressed: () => _goToPage(0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: <Widget>[
                    const Icon(Icons.add, size: 20),
                    Flexible(
                      child: Text(
                        LocaleKeys.add_another_member.tr(),
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Move to next step button
            Expanded(
              child: ElevatedButton(
                onPressed: _nextPage,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: <Widget>[
                    Flexible(
                      child: Text(LocaleKeys.services.tr(), softWrap: true),
                    ),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildServicePreviewPage(List<Service> createdServices) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Success icon and title
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.appColors.successIndicatorContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.successIndicatorContainerHigh,
                ),
                child: Icon(
                  Icons.check_circle,
                  size: 32,
                  color: context.appColors.statusSuccess,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                LocaleKeys.congratulations_added_successfully.tr(),
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.appColors.onSurfaceSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${createdServices.length} ${LocaleKeys.services.tr()}',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.appColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // List of created services
        Expanded(
          child: ListView.separated(
            itemCount: createdServices.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) {
              final Service service = createdServices[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.appColors.surfaceSheet,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.appColors.cardBorderSubtle,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.appColors.primaryContainerMuted,
                      ),
                      child: Icon(
                        Icons.content_cut,
                        color: context.appColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            service.name,
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: context.appColors.onSurfaceSecondary,
                            ),
                          ),
                          Text(
                            '${service.price}',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.appColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.check_circle,
                      color: context.appColors.statusSuccess,
                      size: 24,
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // Buttons
        Row(
          spacing: 12,
          children: <Widget>[
            // Add another service button
            Expanded(
              child: IndicatorButton(
                outlined: true,
                isLoading: false,
                onPressed: () => _goToPage(2),
                icon: const Icon(Icons.add, size: 20),
                text: LocaleKeys.add_services.tr(),
              ),
            ),

            // Complete setup button
            Expanded(
              child: IndicatorButton(
                isLoading: false,
                onPressed: _completeSetup,
                icon: const Icon(Icons.check_circle, size: 20),
                text: LocaleKeys.complete.tr(),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
