import 'package:another_stepper/another_stepper.dart';
import 'package:auto_route/auto_route.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:permission_handler/permission_handler.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/cubit/new_purchase_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/custom_auto_complete_text_field/custom_auto_complete_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';
import 'package:salon_template/widgets/product_card.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/product.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart' hide Country;

part 'widgets/invoice_data.dart';
part 'widgets/payments.dart';
part 'widgets/products.dart';

@RoutePage()
class NewPurchaseView extends StatefulWidget {
  final Function(Purchase)? onPurchaseAdded;
  final Purchase? purchase; // Optional purchase to duplicate

  const NewPurchaseView({super.key, this.onPurchaseAdded, this.purchase});

  @override
  State<NewPurchaseView> createState() => _NewPurchaseViewState();
}

class _NewPurchaseViewState extends State<NewPurchaseView> {
  // Dependencies
  final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();

  final AppServices appServices = GetIt.I<AppServices>();

  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  // App Data
  late final Salon salon = appServices.salon!;

  late final User currentUser = appServices.user!;

  late final User salonOwner = User(name: salon.name, imgUrl: salon.imagePath);

  late final bool createPurchaseForSelfOnly = !PermissionHelper.hasPermission(
    PermissionKey.createPurchaseForAllUsers,
  );

  // Controllers
  final PageController pageController = PageController(initialPage: 0);

  late final TextEditingController cashController;

  late final TextEditingController creditController;

  // Focus Nodes
  final FocusNode supplierNameFocusNode = FocusNode();

  final FocusNode supplierPhoneFocusNode = FocusNode();

  final FocusNode invoiceNumberFocusNode = FocusNode();

  final FocusNode creditNode = FocusNode();

  // Form Keys
  final GlobalKey<FormState> invoiceFrom = GlobalKey<FormState>();

  final GlobalKey<FormState> costForm = GlobalKey<FormState>();

  // UI Configurations
  final EdgeInsets pagePadding = const EdgeInsets.symmetric(horizontal: 0.0);

  final EdgeInsets rowPadding = const EdgeInsets.symmetric(
    vertical: 8.0,
    horizontal: 16.0,
  );

  // Data
  final List<String> allPurchaseCategories = AppStrings.purchaseCategories;

  Widget getStepIndicator(BuildContext context, bool isActive) => Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: isActive
          ? context.appColors.primary
          : context.appColors.unselectedIndicatorColor,
    ),
    child: const Icon(Icons.circle, color: Colors.white, size: 14),
  );

  void animatedJumpToPage(int page) {
    sendStepChangedEvent(page);
    pageController.animateToPage(
      page,
      duration: kThemeAnimationDuration,
      curve: Curves.easeInOut,
    );
  }

  // --- Analytics event helpers ---
  void sendStepChangedEvent(int step) => _eventSender?.addEvent(
    AnalyticsEvent(
      _eventTags.itemClicked,
      properties: <String, dynamic>{
        'item_name': 'new_purchase_step',
        'step_index': step,
        'salon_id': salon.id,
      },
    ),
  );

  void sendPurchaseCreatedEvent(Purchase purchase) => _eventSender?.addEvent(
    AnalyticsEvent(
      _eventTags.itemClicked,
      properties: <String, dynamic>{
        'item_name': 'purchase_created',
        'purchase_id': purchase.id,
        'salon_id': salon.id,
      },
    ),
  );

  @override
  void initState() {
    super.initState();

    // Initialize controllers with purchase data if duplicating
    if (widget.purchase != null) {
      final Purchase p = widget.purchase!;
      cashController = TextEditingController(
        text: p.totalPriceCash > 0 ? p.totalPriceCash.toStringAsFixed(2) : '',
      );
      creditController = TextEditingController(
        text: p.totalPriceCredit > 0
            ? p.totalPriceCredit.toStringAsFixed(2)
            : '',
      );
    } else {
      cashController = TextEditingController();
      creditController = TextEditingController();
    }
  }

  @override
  void dispose() {
    cashController.dispose();
    creditController.dispose();
    supplierNameFocusNode.dispose();
    supplierPhoneFocusNode.dispose();
    invoiceNumberFocusNode.dispose();
    creditNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const <double>[0.1, 1],
          colors: <Color>[
            context.appColors.infoCardHeader,
            context.appColors.surface,
          ],
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.add_purchase.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<NewPurchaseCubit>(
              create: (BuildContext context) {
                final NewPurchaseCubit cubit = NewPurchaseCubit(
                  PurchasesRepository(
                    userId: currentUser.id,
                    salonId: salon.id,
                    apiBaseHelper: apiBaseHelper,
                  ),
                  UserRepository(
                    userId: currentUser.id,
                    salonId: salon.id,
                    apiBaseHelper: apiBaseHelper,
                  ),
                  selectedBeneficiary: createPurchaseForSelfOnly
                      ? currentUser
                      : null,
                );

                // Check if there's a purchase to duplicate in GetIt
                Purchase? purchaseToDuplicate;
                if (widget.purchase != null) {
                  purchaseToDuplicate = widget.purchase;
                }

                // Initialize with purchase data if provided (duplicate mode),
                // otherwise just init module
                if (purchaseToDuplicate != null) {
                  cubit.initWithPurchase(purchaseToDuplicate);
                } else {
                  cubit.initModule();
                }

                // Register the cubit in GetIt for later use.
                if (GetIt.I.isRegistered<NewPurchaseCubit>()) {
                  GetIt.I.unregister<NewPurchaseCubit>();
                }
                GetIt.I.registerSingleton<NewPurchaseCubit>(cubit);

                return cubit;
              },
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child:
              BlocSelector<
                UserSettingsCubit,
                UserSettingsState,
                Tuple3<String, String, Currency?>
              >(
                selector: (UserSettingsState state) =>
                    Tuple3<String, String, Currency?>(
                      state.userPreferences.timeFormat,
                      state.userPreferences.dateFormat,
                      state.salonSettings?.currency,
                    ),
                builder: (BuildContext context, Tuple3<String, String, Currency?> settings) {
                  final String timeFormat = settings.value1;
                  final String dateFormat = settings.value2;
                  final String currency = settings.value3?.code ?? '';

                  return BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                    buildWhen:
                        (NewPurchaseState previous, NewPurchaseState current) =>
                            previous.moduleStatus != current.moduleStatus,
                    builder: (BuildContext context, NewPurchaseState moduleState) {
                      final bool isLoading = moduleState.moduleStatus.isLoading;

                      return Skeletonizer(
                        enabled: isLoading,
                        child: Column(
                          children: <Widget>[
                            // 1. Step indicator.
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 16,
                                bottom: 30,
                              ),
                              child:
                                  BlocBuilder<
                                    NewPurchaseCubit,
                                    NewPurchaseState
                                  >(
                                    buildWhen:
                                        (
                                          NewPurchaseState previous,
                                          NewPurchaseState current,
                                        ) =>
                                            previous.activeIndex !=
                                            current.activeIndex,
                                    builder:
                                        (
                                          BuildContext context,
                                          NewPurchaseState state,
                                        ) => PopScope(
                                          canPop: state.activeIndex == 0,
                                          onPopInvoked: (bool value) {
                                            if (value) {
                                            } else {
                                              sendStepChangedEvent(
                                                state.activeIndex - 1,
                                              );
                                              context
                                                  .read<NewPurchaseCubit>()
                                                  .setActiveIndex(
                                                    state.activeIndex - 1,
                                                  );
                                              animatedJumpToPage(
                                                state.activeIndex - 1,
                                              );
                                            }
                                          },
                                          child: AnotherStepper(
                                            stepperDirection: Axis.horizontal,
                                            activeIndex: state.activeIndex,
                                            activeBarColor:
                                                context.appColors.primary,
                                            inverted: true,
                                            inActiveBarColor:
                                                context.appColors.inputBorder,
                                            stepperList: <StepperData>[
                                              StepperData(
                                                title: StepperText(
                                                  LocaleKeys.invoice_data.tr(),
                                                  textStyle: textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                ),
                                                iconWidget: getStepIndicator(
                                                  context,
                                                  state.activeIndex >= 0,
                                                ),
                                              ),
                                              StepperData(
                                                title: StepperText(
                                                  LocaleKeys.products.tr(),
                                                  textStyle: textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                ),
                                                iconWidget: getStepIndicator(
                                                  context,
                                                  state.activeIndex >= 1,
                                                ),
                                              ),
                                              StepperData(
                                                title: StepperText(
                                                  LocaleKeys.the_pay.tr(),
                                                  textStyle: textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                ),
                                                iconWidget: getStepIndicator(
                                                  context,
                                                  state.activeIndex == 2,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                  ),
                            ),

                            // 2. Page view.
                            Expanded(
                              child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                                buildWhen:
                                    (
                                      NewPurchaseState previous,
                                      NewPurchaseState current,
                                    ) =>
                                        previous.activeIndex !=
                                        current.activeIndex,
                                builder:
                                    (
                                      BuildContext context,
                                      NewPurchaseState state,
                                    ) => PageView(
                                      controller: pageController,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      children: <Widget>[
                                        // 2.1. Invoice data.
                                        BlocBuilder<
                                          NewPurchaseCubit,
                                          NewPurchaseState
                                        >(
                                          buildWhen:
                                              (
                                                NewPurchaseState previous,
                                                NewPurchaseState current,
                                              ) =>
                                                  previous.selectedSupplier !=
                                                      current
                                                          .selectedSupplier ||
                                                  previous.invoiceNumber !=
                                                      current.invoiceNumber,
                                          builder:
                                              (
                                                BuildContext context,
                                                NewPurchaseState state,
                                              ) => InvoiceData(
                                                currentUser: currentUser,
                                                isUserSpecialist:
                                                    createPurchaseForSelfOnly,
                                                createPurchaseForSelfOnly:
                                                    createPurchaseForSelfOnly,
                                                initialSupplierName: state
                                                    .selectedSupplier
                                                    ?.name,
                                                initialSupplierPhone: state
                                                    .selectedSupplier
                                                    ?.phoneNumber,
                                                initialInvoiceNumber:
                                                    state.invoiceNumber,
                                                supplierNameFocusNode:
                                                    supplierNameFocusNode,
                                                supplierPhoneFocusNode:
                                                    supplierPhoneFocusNode,
                                                invoiceNumberFocusNode:
                                                    invoiceNumberFocusNode,
                                                invoiceFrom: invoiceFrom,
                                                allPurchaseCategories:
                                                    allPurchaseCategories,
                                                dateFormat: dateFormat,
                                                timeFormat: timeFormat,
                                                onNext: () {
                                                  sendStepChangedEvent(1);
                                                  context
                                                      .read<NewPurchaseCubit>()
                                                      .setActiveIndex(1);
                                                  animatedJumpToPage(1);
                                                },
                                              ),
                                        ),

                                        // 2.2. Products.
                                        Products(
                                          currency: currency,
                                          onNext: () {
                                            sendStepChangedEvent(2);
                                            context
                                                .read<NewPurchaseCubit>()
                                                .setActiveIndex(2);
                                            final NewPurchaseState state =
                                                context
                                                    .read<NewPurchaseCubit>()
                                                    .state;

                                            // Set total cost to credit controller as a default value.
                                            final double totalCost = state.cost;
                                            context.read<NewPurchaseCubit>()
                                              ..selectPaymentMethod(
                                                PaymentMethod.credit,
                                              )
                                              ..updateCredit(totalCost);

                                            creditController.text = totalCost
                                                .toStringAsFixed(2);

                                            animatedJumpToPage(2);
                                          },
                                          eventSender: _eventSender,
                                          eventTags: _eventTags,
                                        ),

                                        // 2.3. The payments.
                                        Payments(
                                          cashController: cashController,
                                          creditController: creditController,
                                          creditNode: creditNode,
                                          costForm: costForm,
                                          onPurchaseAdded: (Purchase purchase) {
                                            sendPurchaseCreatedEvent(purchase);
                                            if (widget.onPurchaseAdded !=
                                                null) {
                                              widget.onPurchaseAdded!(purchase);
                                            }
                                          },
                                          currency: currency,
                                          eventSender: _eventSender,
                                          eventTags: _eventTags,
                                        ),
                                      ],
                                    ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
        ),
      ),
    );
  }
}
