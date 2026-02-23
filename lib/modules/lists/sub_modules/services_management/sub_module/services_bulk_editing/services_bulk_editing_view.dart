import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_bulk_editing/cubit/services_bulk_editing_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:salon_template/widgets/underline_tab.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:gap/gap.dart';

@RoutePage()
class ServicesBulkEditingView extends StatefulWidget {
  final String currency;
  final VoidCallback? onSubmitted;

  /// initial lists, if unavailable will fetch from repository
  final List<Service>? initialServices;
  final List<ServicesPackage>? initialPackages;

  const ServicesBulkEditingView({
    required this.currency,
    this.onSubmitted,
    this.initialServices,
    this.initialPackages,
    super.key,
  });

  @override
  State<ServicesBulkEditingView> createState() =>
      _ServicesBulkEditingViewState();
}

class _ServicesBulkEditingViewState extends State<ServicesBulkEditingView>
    with TickerProviderStateMixin {
  late final TabController _tabController;

  // drafts are held in cubit state; do not replicate locally
  late final ServicesBulkEditingCubit _cubit;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _cubit = ServicesBulkEditingCubit(
      servicesRepository: ServicesRepository(
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
        salonId: GetIt.I<AppServices>().salon!.id,
        userId: GetIt.I<AppServices>().user!.id,
      ),
    );
    _cubit.load(
      initialServices: widget.initialServices,
      initialPackages: widget.initialPackages,
    );
    // no local drafts
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cubit.close();
    super.dispose();
  }

  bool get _hasChanges {
    final ServicesBulkEditingState state = _cubit.state;
    return state.serviceDrafts.any(
          (BulkEditableService item) => item.isChanged,
        ) ||
        state.packageDrafts.any((BulkEditablePackage item) => item.isChanged);
  }

  List<Service> _allServicesForPicker() => _cubit.state.serviceDrafts
      .map(
        (BulkEditableService draft) =>
            draft.original.copyWith(name: draft.name, price: draft.price),
      )
      .toList();

  Future<void> openServicesPicker(int packageIndex) async {
    final Size size = MediaQuery.of(context).size;

    final List<Service> selectedServices = _cubit
        .state
        .packageDrafts[packageIndex]
        .services
        .toList();
    final List<Service> allServices = _allServicesForPicker();

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.all_services.tr(),
      height: size.height * 0.8,
      confirmText: LocaleKeys.confirm_adding.tr(),
      onConfirm: (BuildContext sheetContext) {
        _cubit.updatePackageDraft(packageIndex, services: selectedServices);
        Navigator.pop(sheetContext);
      },
      widget: (BuildContext sheetContext) => SizedBox(
        height: size.height * 0.8,
        child: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => ListView(
            padding: const EdgeInsets.only(top: 20, bottom: 120),
            shrinkWrap: true,
            children: allServices.map((Service service) {
              final bool isSelected = selectedServices.any(
                (Service s) => s.id == service.id,
              );
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ServiceListTile(
                  service: service,
                  currency: widget.currency,
                  isSelected: isSelected,
                  onTap: () => setState(
                    () => isSelected
                        ? selectedServices.removeWhere(
                            (Service s) => s.id == service.id,
                          )
                        : selectedServices.add(service),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Future<void> _submitBulk() async {
    final ServicesBulkEditingCubit cubit = context
        .read<ServicesBulkEditingCubit>();
    final Either<String, void> result = await cubit.submitBulkChanges();

    if (!mounted) {
      return;
    }

    result.fold(
      (String error) => CustomSnackBar.error(context, message: error),
      (_) {
        CustomSnackBar.successful(
          context,
          message: LocaleKeys.the_services_updated_successfully.tr(),
        );
        widget.onSubmitted?.call();
        context.router.maybePop(true);
      },
    );
  }

  Future<void> _showPreviewAndSubmit() async {
    if (!_hasChanges) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.there_are_no_changes_to_save.tr(),
      );
      return;
    }

    final ServicesBulkEditingState state = _cubit.state;
    final List<BulkEditableService> changedServices = state.serviceDrafts
        .where((BulkEditableService item) => item.isChanged)
        .toList();
    final List<BulkEditablePackage> changedPackages = state.packageDrafts
        .where((BulkEditablePackage item) => item.isChanged)
        .toList();

    await CustomBottomSheet.show(
      context,
      title: 'Preview Changes',
      confirmText: LocaleKeys.save_changes.tr(),
      onConfirm: (BuildContext sheetContext) {
        Navigator.of(sheetContext).pop();
        _submitBulk();
      },
      widget: (BuildContext context) => ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 120),
        children: <Widget>[
          if (changedServices.isNotEmpty) ...<Widget>[
            Text(
              LocaleKeys.services.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...changedServices.map(
              (BulkEditableService service) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(service.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    MoneyText(currency: widget.currency, value: service.price),
                  ],
                ),
              ),
            ),
            const Gap(12),
          ],
          if (changedPackages.isNotEmpty) ...<Widget>[
            Text(
              LocaleKeys.services_packages.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...changedPackages.map(
              (BulkEditablePackage servicesPackage) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(servicesPackage.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    MoneyText(
                      currency: widget.currency,
                      value: servicesPackage.price,
                    ),
                    Text(
                      servicesPackage.services
                          .map((Service service) => service.name)
                          .join(', '),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildServiceTile(BulkEditableService service, int index) {
    final String imageUrl = service.original.imgUrl?.trim() ?? '';
    final bool hasImage = imageUrl.isNotEmpty;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              radius: 24,
              backgroundColor: kWhiteColor200,
              backgroundImage: hasImage
                  ? CachedNetworkImageProvider(imageUrl)
                  : null,
              child: hasImage
                  ? null
                  : const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: kDarkWhiteColor500,
                    ),
            ),
            const Gap(12),
            Expanded(
              child: Row(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 6,
                    child: BorderlessTextField(
                      initialValue: service.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.service_name.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kBlackColor900,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.titleMedium?.copyWith(
                                color: kRedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onChanged: (String value) {
                        _cubit.updateServiceDraft(index, name: value);
                      },
                    ),
                  ),

                  Expanded(
                    flex: 4,
                    child: BorderlessTextField(
                      initialValue: service.price.toString(),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.price.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kBlackColor900,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.titleMedium?.copyWith(
                                color: kRedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        PriceInputFormatter(),
                      ],
                      prefixWidget: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12.0),
                        child: MoneyText(
                          currency: widget.currency,
                          value: null,
                          currencyStyle: textTheme.headlineLarge,
                        ),
                      ),
                      onChanged: (String value) {
                        final double? parsed = double.tryParse(value);
                        if (parsed != null) {
                          _cubit.updateServiceDraft(index, price: parsed);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageTile(BulkEditablePackage servicesPackage, int index) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String imageUrl = servicesPackage.original.imgUrl?.trim() ?? '';
    final bool hasImage = imageUrl.isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              radius: 24,
              backgroundColor: kWhiteColor200,
              backgroundImage: hasImage
                  ? CachedNetworkImageProvider(imageUrl)
                  : null,
              child: hasImage
                  ? null
                  : const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: kDarkWhiteColor500,
                    ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                children: <Widget>[
                  Row(
                    spacing: 8,
                    children: <Widget>[
                      Expanded(
                        flex: 6,
                        child: BorderlessTextField(
                          initialValue: servicesPackage.name,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                          labelWidget: RichText(
                            text: TextSpan(
                              text: LocaleKeys.service_name.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kBlackColor900,
                              ),
                              children: <TextSpan>[
                                TextSpan(
                                  text: ' *',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: kRedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          onChanged: (String value) {
                            _cubit.updatePackageDraft(index, name: value);
                          },
                        ),
                      ),

                      Expanded(
                        flex: 4,
                        child: BorderlessTextField(
                          initialValue: servicesPackage.price.toString(),
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                          labelWidget: RichText(
                            text: TextSpan(
                              text: LocaleKeys.price.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kBlackColor900,
                              ),
                              children: <TextSpan>[
                                TextSpan(
                                  text: ' *',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: kRedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[
                            PriceInputFormatter(),
                          ],
                          prefixWidget: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: 12.0,
                            ),
                            child: MoneyText(
                              currency: widget.currency,
                              value: null,
                              currencyStyle: textTheme.headlineLarge,
                            ),
                          ),
                          onChanged: (String value) {
                            final double? parsed = double.tryParse(value);
                            if (parsed != null) {
                              _cubit.updatePackageDraft(index, price: parsed);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  kGap14,
                  // Column(
                  //   crossAxisAlignment: CrossAxisAlignment.end,
                  //   children: <Widget>[
                  //     TextButton(
                  //       onPressed: () => openServicesPicker(index),
                  //       child: Text(
                  //         '${servicesPackage.services.length} ${LocaleKeys.services.tr()}',
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  const Divider(height: 1),
                  kGap10,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        LocaleKeys.services.tr(),
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        '(${servicesPackage.services.length})',
                        style: textTheme.titleSmall?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                      ),
                    ],
                  ),
                  kGap8,

                  // services list
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      alignment: WrapAlignment.start,
                      runAlignment: WrapAlignment.start,
                      children: servicesPackage.services
                          .map(
                            (Service service) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: kWhiteColor100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(service.name),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  kGap20,

                  // edit services button
                  OutlinedButton(
                    onPressed: () => openServicesPicker(index),
                    child: Text(LocaleKeys.edit_services.tr()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: kLinearGradientDecoration,
    child: BlocProvider<ServicesBulkEditingCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bulk Edit Services & Packages'),
          leading: NavigationHelper.buildBackButton(context),
          bottom: UnderlineTabs(
            controller: _tabController,
            fillWidth: true,
            backgroundColor: kTransparent,
            slim: true,
            tabs: <String>[
              LocaleKeys.services.tr(),
              LocaleKeys.services_packages.tr(),
            ],
          ),
        ),
        body: Column(
          children: <Widget>[
            Expanded(
              child: TabBarView(
                controller: _tabController,
                clipBehavior: Clip.none,
                children: <Widget>[
                  BlocBuilder<
                    ServicesBulkEditingCubit,
                    ServicesBulkEditingState
                  >(
                    buildWhen:
                        (
                          ServicesBulkEditingState previous,
                          ServicesBulkEditingState current,
                        ) => previous.serviceDrafts != current.serviceDrafts,
                    builder:
                        (BuildContext context, ServicesBulkEditingState state) {
                          logger.i(
                            'Rebuilding services list. Number of service drafts: ${state.serviceDrafts.length}',
                          );
                          if (state.serviceDrafts.isEmpty) {
                            return Column(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                EmptyState(
                                  title: LocaleKeys.empty_service_message.tr(),
                                ),
                              ],
                            );
                          }
                          return ListView.builder(
                            padding: const EdgeInsets.only(
                              top: 12,
                              bottom: 120,
                            ),
                            itemCount: state.serviceDrafts.length,
                            itemBuilder: (BuildContext context, int index) =>
                                _buildServiceTile(
                                  state.serviceDrafts[index],
                                  index,
                                ),
                          );
                        },
                  ),
                  BlocBuilder<
                    ServicesBulkEditingCubit,
                    ServicesBulkEditingState
                  >(
                    buildWhen:
                        (
                          ServicesBulkEditingState previous,
                          ServicesBulkEditingState current,
                        ) => previous.packageDrafts != current.packageDrafts,
                    builder:
                        (BuildContext context, ServicesBulkEditingState state) {
                          logger.i(
                            'Rebuilding packages list. Number of package drafts: ${state.packageDrafts.length}',
                          );
                          if (state.packageDrafts.isEmpty) {
                            return Column(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                EmptyState(
                                  title: LocaleKeys.empty_service_message.tr(),
                                ),
                              ],
                            );
                          }
                          return ListView.builder(
                            padding: const EdgeInsets.only(
                              top: 12,
                              bottom: 120,
                            ),
                            itemCount: state.packageDrafts.length,
                            itemBuilder: (BuildContext context, int index) =>
                                _buildPackageTile(
                                  state.packageDrafts[index],
                                  index,
                                ),
                          );
                        },
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child:
                    BlocBuilder<
                      ServicesBulkEditingCubit,
                      ServicesBulkEditingState
                    >(
                      builder:
                          (
                            BuildContext context,
                            ServicesBulkEditingState state,
                          ) => IndicatorButton(
                            text: LocaleKeys.save_changes.tr(),
                            onLoadingText: LocaleKeys.saving_changes.tr(),
                            isLoading: state.requestStatus.isLoading,
                            onPressed: () {
                              if (state.requestStatus.isLoading) {
                                return;
                              }
                              _showPreviewAndSubmit();
                            },
                          ),
                    ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
