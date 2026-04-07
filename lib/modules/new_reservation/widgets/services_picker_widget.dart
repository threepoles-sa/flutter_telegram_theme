part of '../new_reservation_view.dart';

class ServicesPickerWidget extends StatefulWidget {
  final String currency;
  final Future<void> Function({
    required BuildContext context,
    required NewReservationState state,
    required String currency,
  })
  pickServices;

  const ServicesPickerWidget({
    required this.currency,
    required this.pickServices,
    super.key,
  });

  @override
  State<ServicesPickerWidget> createState() => _ServicesPickerWidgetState();
}

class _ServicesPickerWidgetState extends State<ServicesPickerWidget>
    with SingleTickerProviderStateMixin {
  late final Size size = context.mediaQuery.size;
  late final TextTheme textTheme = context.textTheme;
  final TextEditingController searchController = TextEditingController();
  final PageController pageController = PageController();
  late final TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      final int selected = tabController.index;
      final int currentIndex = context
          .read<NewReservationCubit>()
          .state
          .servicesPageIndex;
      if (selected != currentIndex) {
        searchController.clear();
        context.read<NewReservationCubit>().setServicesPageIndex(
          selected,
          resetSearch: true,
        );
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    pageController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: kScaffoldPadding,
    child: BlocBuilder<NewReservationCubit, NewReservationState>(
      buildWhen: (NewReservationState previous, NewReservationState current) =>
          previous.requestStatus != current.requestStatus ||
          previous.availableServices != current.availableServices ||
          previous.availableServicesPackages !=
              current.availableServicesPackages ||
          previous.selectedServices != current.selectedServices ||
          previous.selectedServicesPackages !=
              current.selectedServicesPackages ||
          previous.searchQuery != current.searchQuery ||
          previous.foundedServices != current.foundedServices ||
          previous.foundedServicesPackages != current.foundedServicesPackages ||
          previous.servicesPageIndex != current.servicesPageIndex,
      builder: (BuildContext context, NewReservationState state) {
        final AppColors appColors = Theme.of(context).extension<AppColors>()!;
        final bool isLoading = state.requestStatus.isLoading;
        final List<Service> selectedService = state.selectedServices.toList();
        final List<ServicesPackage> selectedServicesPackages = state
            .selectedServicesPackages
            .toList();
        final List<Service> availableServices = List<Service>.from(
          state.availableServices ?? const <Service>[],
        );
        for (final Service service in selectedService) {
          if (!availableServices.any((Service item) => item.id == service.id)) {
            availableServices.add(service);
          }
        }
        for (final Service service
            in state.reservation?.services ?? <Service>[]) {
          if (!availableServices.any((Service item) => item.id == service.id)) {
            availableServices.add(service);
          }
        }

        final List<ServicesPackage> availableServicesPackages =
            List<ServicesPackage>.from(
              state.availableServicesPackages ?? const <ServicesPackage>[],
            );
        for (final ServicesPackage servicePackage in selectedServicesPackages) {
          if (!availableServicesPackages.any(
            (ServicesPackage item) => item.id == servicePackage.id,
          )) {
            availableServicesPackages.add(servicePackage);
          }
        }
        for (final ServicesPackage servicePackage
            in state.reservation?.servicesPackage ?? <ServicesPackage>[]) {
          if (!availableServicesPackages.any(
            (ServicesPackage item) => item.id == servicePackage.id,
          )) {
            availableServicesPackages.add(servicePackage);
          }
        }

        final List<Service> foundedServices = state.searchQuery.isEmpty
            ? availableServices
            : availableServices.search(state.searchQuery);
        final List<ServicesPackage> foundedServicesPackages =
            state.searchQuery.isEmpty
            ? availableServicesPackages
            : availableServicesPackages.search(state.searchQuery);
        final int servicesPageIndex = state.servicesPageIndex;

        // Keep TabController in sync with current cubit page index
        if (tabController.index != servicesPageIndex &&
            !tabController.indexIsChanging) {
          tabController.animateTo(servicesPageIndex);
        }

        return Column(
          children: <Widget>[
            // Services & packages tabs
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: UnderlineTabs(
                controller: tabController,
                fillWidth: true,
                slim: true,
                onTap: (int selected) {
                  if (selected != servicesPageIndex) {
                    searchController.clear();
                    context.read<NewReservationCubit>().setServicesPageIndex(
                      selected,
                      resetSearch: true,
                    );
                  }
                },
                tabs: <String>[
                  LocaleKeys.services,
                  LocaleKeys.services_packages,
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18.0),
              child: BorderlessTextField(
                controller: searchController,
                labelWidget: Text(
                  LocaleKeys.search_by_service_or_package_name.tr(),
                  style: textTheme.bodyLarge?.copyWith(
                    color: appColors.onSurfaceTertiary,
                    fontSize: 17,
                  ),
                ),
                onChanged: (String value) => context
                    .read<NewReservationCubit>()
                    .updateSearchQuery(value),
                suffixWidget: state.searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          context.read<NewReservationCubit>().updateSearchQuery(
                            '',
                          );
                          searchController.clear();
                        },
                        icon: Icon(Icons.close, color: appColors.onSurface),
                      )
                    : Icon(Icons.search, color: appColors.onSurface),
              ),
            ),

            // Services & packages list
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: <Widget>[
                  // Services
                  foundedServices.isEmpty
                      ? Center(
                          child: Text(
                            LocaleKeys.no_services_found.tr(),
                            style: textTheme.bodyMedium,
                          ),
                        )
                      : RepaintBoundary(
                          child: ListView.builder(
                            key: const PageStorageKey('services_list'),
                            itemCount: foundedServices.length,
                            itemBuilder: (BuildContext context, int index) {
                              final Service service = foundedServices[index];

                              final bool isSelected = selectedService.any(
                                (Service s) => s.id == service.id,
                              );
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: ServiceListTile(
                                  key: ValueKey('service_${service.id}'),
                                  currency: widget.currency,
                                  service: service,
                                  isSelected: isSelected,
                                  shape: isSelected
                                      ? kSelectedCardShapeBorder
                                      : kUnSelectedCardShapeBorder,
                                  onTap: () => isLoading
                                      ? null
                                      : context
                                            .read<NewReservationCubit>()
                                            .onSelectService(service),
                                ),
                              );
                            },
                          ),
                        ),

                  // Services packages
                  foundedServicesPackages.isEmpty
                      ? Center(
                          child: Text(
                            LocaleKeys.no_services_packages_found.tr(),
                            style: textTheme.bodyMedium,
                          ),
                        )
                      : RepaintBoundary(
                          child: ListView.builder(
                            key: const PageStorageKey('packages_list'),
                            itemCount: foundedServicesPackages.length,
                            itemBuilder: (BuildContext context, int index) {
                              final ServicesPackage servicePackage =
                                  foundedServicesPackages[index];
                              final bool isSelected = selectedServicesPackages
                                  .any(
                                    (ServicesPackage s) =>
                                        s.id == servicePackage.id,
                                  );
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: ServiceListTile(
                                  key: ValueKey('package_${servicePackage.id}'),
                                  currency: widget.currency,
                                  service: servicePackage,
                                  isSelected: isSelected,
                                  shape: isSelected
                                      ? kSelectedCardShapeBorder
                                      : kUnSelectedCardShapeBorder,
                                  onTap: () => isLoading
                                      ? null
                                      : context
                                            .read<NewReservationCubit>()
                                            .onSelectServicesPackage(
                                              servicePackage,
                                            ),
                                ),
                              );
                            },
                          ),
                        ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
