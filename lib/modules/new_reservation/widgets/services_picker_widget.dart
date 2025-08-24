part of '../new_reservation_view.dart';

class ServicesPickerWidget extends StatefulWidget {
  final String currency;
  final Future<void> Function({
    required BuildContext context,
    required NewReservationState state,
    required String currency,
  }) pickServices;

  const ServicesPickerWidget({
    required this.currency,
    required this.pickServices,
    super.key,
  });

  @override
  State<ServicesPickerWidget> createState() => _ServicesPickerWidgetState();
}

class _ServicesPickerWidgetState extends State<ServicesPickerWidget> {
  late final Size size = context.mediaQuery.size;
  late final TextTheme textTheme = context.textTheme;
  final TextEditingController searchController = TextEditingController();
  final PageController pageController = PageController();

  @override
  Widget build(BuildContext context) => Padding(
        padding: kScaffoldPadding,
        child: BlocBuilder<NewReservationCubit, NewReservationState>(
          buildWhen: (
            NewReservationState previous,
            NewReservationState current,
          ) =>
              previous.requestStatus != current.requestStatus ||
              previous.availableServices != current.availableServices ||
              previous.availableServicesPackages !=
                  current.availableServicesPackages ||
              previous.selectedServices != current.selectedServices ||
              previous.selectedServicesPackages !=
                  current.selectedServicesPackages ||
              previous.searchQuery != current.searchQuery ||
              previous.foundedServices != current.foundedServices ||
              previous.foundedServicesPackages !=
                  current.foundedServicesPackages ||
              previous.servicesPageIndex != current.servicesPageIndex,
          builder: (BuildContext context, NewReservationState state) {
            final bool isLoading = state.requestStatus.isLoading;
            final List<Service> selectedService =
                state.selectedServices.toList();
            final List<ServicesPackage> selectedServicesPackages =
                state.selectedServicesPackages.toList();
            final List<Service> foundedServices =
                List<Service>.from(state.foundedServices);
            final List<ServicesPackage> foundedServicesPackages =
                List<ServicesPackage>.from(state.foundedServicesPackages);
            final int servicesPageIndex = state.servicesPageIndex;

            return Column(
              children: <Widget>[
                // Services & packages toggle buttons
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12.0,
                  ),
                  child: LayoutBuilder(
                    builder: (
                      BuildContext context,
                      BoxConstraints constraints,
                    ) =>
                        ToggleButtons(
                      isSelected: <bool>[
                        servicesPageIndex == 0,
                        servicesPageIndex == 1,
                      ],
                      constraints: BoxConstraints.expand(
                        width: constraints.maxWidth * 0.45,
                      ),
                      onPressed: (int selected) {
                        context
                            .read<NewReservationCubit>()
                            .setServicesPageIndex(selected);
                        // context.read<NewReservationCubit>().updateSearchQuery(
                        //       selected == 0 ? '' : state.searchQuery,
                        //     );
                        pageController.animateToPage(
                          selected,
                          duration: kThemeAnimationDuration,
                          curve: Curves.easeInOut,
                        );
                      },
                      children: <Widget>[
                        ToggleOption(
                          isSelected: servicesPageIndex == 0,
                          title: LocaleKeys.services.tr(),
                        ),
                        ToggleOption(
                          isSelected: servicesPageIndex == 1,
                          title: LocaleKeys.services_packages.tr(),
                        ),
                      ],
                    ),
                  ),
                ),

                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 18.0,
                  ),
                  child: BorderlessTextField(
                    controller: searchController,
                    labelWidget: Text(
                      LocaleKeys.search_by_service_or_package_name.tr(),
                      style: textTheme.bodyLarge?.copyWith(
                        color: kDarkWhiteColor400,
                        fontSize: 17,
                      ),
                    ),
                    onChanged: (String value) => context
                        .read<NewReservationCubit>()
                        .updateSearchQuery(value),
                    suffixWidget: state.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              context
                                  .read<NewReservationCubit>()
                                  .updateSearchQuery('');
                              searchController.clear();
                            },
                            icon: const Icon(
                              Icons.close,
                              color: kBlackColor,
                            ),
                          )
                        : const Icon(
                            Icons.search,
                            color: kBlackColor,
                          ),
                  ),
                ),

                // Services & packages list
                Expanded(
                  child: PageView(
                    controller: pageController,
                    onPageChanged: (int page) {
                      context
                          .read<NewReservationCubit>()
                          .setServicesPageIndex(page);
                    },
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
                                  final Service service =
                                      foundedServices[index];

                                  final bool isSelected = selectedService
                                      .any((s) => s.id == service.id);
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
                                  final bool isSelected =
                                      selectedServicesPackages.any(
                                          (s) => s.id == servicePackage.id);
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),
                                    child: ServiceListTile(
                                      key: ValueKey(
                                        'package_${servicePackage.id}',
                                      ),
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
