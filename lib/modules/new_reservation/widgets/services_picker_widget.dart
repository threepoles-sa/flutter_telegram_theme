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
  final PageController pageController = PageController();

  String searchQuery = '';
  int pageIndex = 0;

  @override
  Widget build(BuildContext context) => Padding(
        padding: kScaffoldPadding,
        child: BlocBuilder<NewReservationCubit, NewReservationState>(
          buildWhen: (
            NewReservationState previous,
            NewReservationState current,
          ) =>
              previous.availableServices != current.availableServices ||
              previous.availableServicesPackages !=
                  current.availableServicesPackages ||
              previous.selectedServices != current.selectedServices ||
              previous.selectedServicesPackages !=
                  current.selectedServicesPackages,
          builder: (BuildContext context, NewReservationState state) {
            logger.i('selectedServices: ${state.selectedServices}');
            final List<Service> selectedService =
                state.selectedServices.toList();
            final List<ServicesPackage> selectedServicesPackages =
                state.selectedServicesPackages.toList();
            final List<Service> foundedServices =
                state.availableServices.search(searchQuery);
            final List<ServicesPackage> foundedServicesPackages =
                state.availableServicesPackages.search(searchQuery);
            return Column(
              children: [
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
                        pageIndex == 0,
                        pageIndex == 1,
                      ],
                      constraints: BoxConstraints.expand(
                        width: constraints.maxWidth * 0.45,
                      ),
                      onPressed: (int selected) {
                        pageIndex = selected;
                        searchQuery = selected == 0 ? '' : searchQuery;
                        pageController.animateToPage(
                          selected,
                          duration: kThemeAnimationDuration,
                          curve: Curves.easeInOut,
                        );
                      },
                      children: <Widget>[
                        ToggleOption(
                          isSelected: pageIndex == 0,
                          title: LocaleKeys.services.tr(),
                        ),
                        ToggleOption(
                          isSelected: pageIndex == 1,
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
                    labelWidget: Text(
                      LocaleKeys.search_by_service_or_package_name.tr(),
                      style: textTheme.bodyLarge?.copyWith(
                        color: kDarkWhiteColor400,
                        fontSize: 17,
                      ),
                    ),
                    // onChanged: (String value) => setter(
                    //   () => searchQuery = value,
                    // ),
                    suffixWidget: const Icon(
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
                      // setter(
                      //   () {
                      pageIndex = page;
                      searchQuery = page == 0 ? '' : searchQuery;
                      //   },
                      // );
                    },
                    children: <Widget>[
                      // Services
                      ListView(
                        children: <Widget>[
                          for (Service service in foundedServices)
                            ServiceListTile(
                              currency: widget.currency,
                              service: service,

                              isSelected: selectedService.contains(
                                service,
                              ),
                              // onTap: () => setter(
                              //   () => selectedService.onSelect(
                              //     service,
                              //   ),
                              // ),
                              onTap: () => context
                                  .read<NewReservationCubit>()
                                  .onSelectService(service),
                            ),
                        ],
                      ),

                      // Services packages
                      ListView(
                        children: <Widget>[
                          for (ServicesPackage servicePackage
                              in foundedServicesPackages)
                            ServiceListTile(
                              currency: widget.currency,
                              service: servicePackage,
                              isSelected: selectedServicesPackages.contains(
                                servicePackage,
                              ),
                              onTap: () => context
                                  .read<NewReservationCubit>()
                                  .onSelectServicesPackage(servicePackage),
                            ),
                        ],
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
