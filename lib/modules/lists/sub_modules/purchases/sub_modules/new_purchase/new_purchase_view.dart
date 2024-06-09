import 'package:another_stepper/another_stepper.dart';
import 'package:auto_route/auto_route.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:autocomplete_textfield/autocomplete_textfield.dart';
import 'package:dartz/dartz.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/form_validator.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/supplier.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/cubit/new_purchase_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/custom_auto_complete_text_field/custom_auto_complete_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';
import 'package:salon_template/widgets/product_card.dart';

@RoutePage()
class NewPurchaseView extends StatelessWidget {
  final Function(Purchase)? onPurchaseAdded;

  const NewPurchaseView({super.key, this.onPurchaseAdded});

  Widget getStepIndicator(bool isActive) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? kPrimaryColor : kDarkWhiteColor400,
        ),
        child: const Icon(
          Icons.circle,
          color: Colors.white,
          size: 14,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = MediaQuery.of(context).size;
    final PageController pageController = PageController(initialPage: 0);
    final StackRouter appRouter = context.router;
    final TextStyle? fieldLabelTextStyle =
        textTheme.titleSmall?.copyWith(color: kWhiteColor300);
    const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: 0.0);
    const EdgeInsets rowPadding =
        EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0);
    final TextEditingController cashController = TextEditingController();
    final TextEditingController creditController = TextEditingController();
    final GlobalKey<AutoCompleteTextFieldState<Supplier?>>
        autoCompleteFieldKey =
        GlobalKey<AutoCompleteTextFieldState<Supplier?>>();
    final AppServices appServices = GetIt.I<AppServices>();
    final Salon salon = appServices.salon!;
    final User currentUser = appServices.user!;
    final User salonOwner = User(
      name: salon.name,
      imgUrl: salon.imagePath,
    );
    final bool isRtl = context.isRtl;
    const List<String> allPurchaseCategories = AppStrings.purchaseCategories;
    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();

    // Fields controllers.
    final TextEditingController supplierNameController =
        TextEditingController();
    final TextEditingController supplierPhoneController =
        TextEditingController();
    final TextEditingController invoiceNumberController =
        TextEditingController();

    final FocusNode supplierNameFocusNode = FocusNode();
    final FocusNode supplierPhoneFocusNode = FocusNode();
    final FocusNode invoiceNumberFocusNode = FocusNode();
    final FocusNode creditNode = FocusNode();

    final GlobalKey<FormState> invoiceFrom = GlobalKey<FormState>();
    final GlobalKey<FormState> costForm = GlobalKey<FormState>();

    void animatedJumpToPage(int page) => pageController.animateToPage(
          page,
          duration: kThemeAnimationDuration,
          curve: Curves.easeInOut,
        );

    void newProductSheet({
      required BuildContext context,
      int? index,
      Product? product,
      String? initProductName,
      double? productPrice,
      int? productQuantity,
    }) {
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      double? price = productPrice;
      int? quantity = productQuantity;
      String? productName = initProductName;
      String? selectedCategory = product?.category;
      Product? selectedProduct = product;
      final FocusNode nameNode = FocusNode();
      final FocusNode priceNode = FocusNode();
      final FocusNode quantityNode = FocusNode();
      final TextEditingController nameController =
          TextEditingController(text: initProductName);
      final TextEditingController priceController =
          TextEditingController(text: productPrice?.toString() ?? '');
      final TextEditingController quantityController =
          TextEditingController(text: productQuantity?.toString() ?? '');

      CustomBottomSheet.show(
        context,
        title: LocaleKeys.adding_products.tr(),
        height: 520,
        onConfirm: (BuildContext sheetContext) {
          formKey.currentState?.validate();

          logger.i((price ?? 0) * (quantity ?? 0));

          if (productName == null || price == null || quantity == null) {
            return null;
          }
          if (selectedCategory == null) {
            return CustomSnackBar.warning(
              context,
              message: LocaleKeys.select_product_type.tr(),
            );
          }

          product == null
              ? context.read<NewPurchaseCubit>().addProduct(
                    selectedProduct?.copyWith(
                          name: productName ?? '',
                          cost: price ?? 0,
                          quantity: quantity ?? 0,
                          totalCost: (price ?? 0) * (quantity ?? 0),
                          category: selectedCategory,
                        ) ??
                        Product(
                          name: productName ?? '',
                          cost: price ?? 0,
                          quantity: quantity ?? 0,
                          totalCost: (price ?? 0) * (quantity ?? 0),
                          category: selectedCategory,
                        ),
                  )
              : context.read<NewPurchaseCubit>().updateProduct(
                    index: index ?? 0,
                    product: selectedProduct?.copyWith(
                          name: productName ?? '',
                          cost: price ?? 0,
                          quantity: quantity ?? 0,
                          totalCost: (price ?? 0) * (quantity ?? 0),
                          category: selectedCategory,
                        ) ??
                        Product(
                          name: productName ?? '',
                          cost: price ?? 0,
                          quantity: quantity ?? 0,
                          totalCost: (price ?? 0) * (quantity ?? 0),
                          category: selectedCategory,
                        ),
                  );
          Navigator.of(sheetContext).pop();
        },
        widget: (BuildContext sheetContext) => Padding(
          padding: const EdgeInsets.only(
            top: 14.0,
          ),
          child: StatefulBuilder(
            builder: (
              BuildContext context,
              stater,
            ) =>
                Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: RichText(
                      text: TextSpan(
                        text: LocaleKeys.product_type.tr(),
                        style: textTheme.titleMedium,
                        children: const <InlineSpan>[
                          kMandatoryField,
                        ],
                      ),
                    ),
                  ),

                  // Categories
                  Expanded(
                    child: MasonryGridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      itemCount: AppStrings.productsCategories.length,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (BuildContext context, int index) {
                        final String category =
                            AppStrings.productsCategories[index];
                        final bool isSelected = category == selectedCategory;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              stater(() => selectedCategory = category),
                          child: Container(
                            margin: const EdgeInsetsDirectional.only(
                              bottom: 12.0,
                              end: 8,
                            ),
                            decoration: kContainerDecoration.copyWith(
                              color:
                                  isSelected ? kPrimaryColor100 : kWhiteColor,
                              border: Border.all(
                                color:
                                    isSelected ? kPrimaryColor : kWhiteColor200,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                // CheckBox widget
                                OutlineRadioButton<String>(
                                  value: category,
                                  groupValue: selectedCategory,
                                  onChanged: (
                                    String? value,
                                  ) =>
                                      stater(
                                    () {
                                      selectedCategory = value;
                                    },
                                  ),
                                ),

                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: 8.0,
                                      top: 4,
                                      bottom: 4,
                                    ),
                                    child: AutoSizeText(
                                      category.tr(),
                                      maxLines: 3,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w400,
                                        color: kDarkWhiteColor500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Product name text field
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8.0,
                    ),
                    child: BorderlessTextField(
                      controller: nameController,
                      focusNode: nameNode,
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () => priceNode.requestFocus(),
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.product_name.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            color: kDarkWhiteColor400,
                          ),
                          children: const <InlineSpan>[
                            kMandatoryField,
                          ],
                        ),
                      ),
                      suffixWidget: productName.isBlank
                          ? null
                          : GestureDetector(
                              onTap: () {
                                productName = null;
                                nameController.clear();

                                stater(() {});
                              },
                              child: const Icon(
                                Icons.close,
                                color: kDarkWhiteColor500,
                              ),
                            ),
                      onChanged: (
                        String? value,
                      ) {
                        productName = value;
                        selectedProduct = selectedProduct?.copyWith(
                          name: value ?? '',
                        );
                        stater(() {});
                      },
                      validator: (String? value) => value.isBlank
                          ? LocaleKeys.enter_product_name.tr()
                          : null,
                    ),
                  ),

                  // Price and quantity fields
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: BorderlessTextField(
                            focusNode: priceNode,
                            controller: priceController,
                            textInputAction: TextInputAction.next,
                            inputFormatters: kPriceFormatter,
                            onEditingComplete: () =>
                                quantityNode.requestFocus(),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            labelWidget: RichText(
                              text: TextSpan(
                                text: LocaleKeys.price.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  color: kDarkWhiteColor400,
                                ),
                                children: const <InlineSpan>[
                                  kMandatoryField,
                                ],
                              ),
                            ),
                            onChanged: (String? value) {
                              price = double.tryParse(
                                value ?? '0',
                              );
                            },
                            validator: (String? value) => value.isBlank
                                ? LocaleKeys.enter_product_quantity.tr()
                                : null,
                          ),
                        ),
                        kHorizontalSpace,
                        Expanded(
                          child: BorderlessTextField(
                            focusNode: quantityNode,
                            controller: quantityController,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            labelWidget: RichText(
                              text: TextSpan(
                                text: LocaleKeys.quantity.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  color: kDarkWhiteColor400,
                                ),
                                children: const <InlineSpan>[
                                  kMandatoryField,
                                ],
                              ),
                            ),
                            onChanged: (String? value) {
                              quantity = int.tryParse(
                                value ?? '0',
                              );
                            },
                            validator: (String? value) => value.isBlank
                                ? LocaleKeys.enter_product_price.tr()
                                : null,
                          ),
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
    }

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.adding_purchase.tr()),
        ),
        body: BlocProvider<NewPurchaseCubit>(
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
              isDemoMode: salon.status.isDemo,
              beneficiary: currentUser,
            );

            cubit.initModule();
            return cubit;
          },
          child: Column(
            children: <Widget>[
              // 1. Step indicator.
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 30),
                child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                  buildWhen:
                      (NewPurchaseState previous, NewPurchaseState current) =>
                          previous.activeIndex != current.activeIndex,
                  builder: (BuildContext context, NewPurchaseState state) =>
                      PopScope(
                    canPop: state.activeIndex == 0,
                    onPopInvoked: (bool value) {
                      if (value) {
                        appRouter.maybePop();
                      } else {
                        context
                            .read<NewPurchaseCubit>()
                            .setActiveIndex(state.activeIndex - 1);
                        animatedJumpToPage(state.activeIndex - 1);
                      }
                    },
                    child: AnotherStepper(
                      stepperDirection: Axis.horizontal,
                      activeIndex: state.activeIndex,
                      activeBarColor: kPrimaryColor,
                      inverted: true,
                      inActiveBarColor: kWhiteColor300,
                      stepperList: <StepperData>[
                        StepperData(
                          title: StepperText(
                            LocaleKeys.invoice_data.tr(),
                            textStyle: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w400),
                          ),
                          iconWidget: getStepIndicator(
                            state.activeIndex >= 0,
                          ),
                        ),
                        StepperData(
                          title: StepperText(
                            LocaleKeys.products.tr(),
                            textStyle: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w400),
                          ),
                          iconWidget: getStepIndicator(
                            state.activeIndex >= 1,
                          ),
                        ),
                        StepperData(
                          title: StepperText(
                            LocaleKeys.the_pay.tr(),
                            textStyle: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w400),
                          ),
                          iconWidget: getStepIndicator(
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
                child: PageView(
                  controller: pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: <Widget>[
                    // 2.1. Invoice data.
                    Padding(
                      padding: pagePadding,
                      child: Column(
                        children: <Widget>[
                          // Form
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.only(bottom: 120),
                              child: Form(
                                key: invoiceFrom,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    // Date & Time of purchase.
                                    Padding(
                                      padding: rowPadding,
                                      child: BlocBuilder<NewPurchaseCubit,
                                          NewPurchaseState>(
                                        buildWhen: (
                                          NewPurchaseState previous,
                                          NewPurchaseState current,
                                        ) =>
                                            previous.purchasedTime !=
                                                current.purchasedTime ||
                                            previous.purchasedDate !=
                                                current.purchasedDate,
                                        builder: (
                                          BuildContext context,
                                          NewPurchaseState state,
                                        ) =>
                                            Row(
                                          children: <Widget>[
                                            // Purchase date.
                                            Expanded(
                                              child: BorderlessTextField(
                                                enabled: false,
                                                initialValue: state
                                                        .purchasedDate
                                                        ?.formatDate() ??
                                                    '',
                                                onTap: () async {
                                                  final DateTime? pickedDate =
                                                      await DateTimeHelper
                                                          .datePicker(
                                                    context: context,
                                                    title: LocaleKeys
                                                        .purchase_date
                                                        .tr(),
                                                    initialDate:
                                                        state.purchasedDate,
                                                    maxDate: DateTime.now(),
                                                  );

                                                  if (pickedDate != null) {
                                                    context
                                                        .read<
                                                            NewPurchaseCubit>()
                                                        .setPurchasedDate(
                                                          pickedDate,
                                                        );
                                                  }
                                                },
                                                labelWidget: RichText(
                                                  text: TextSpan(
                                                    text: LocaleKeys
                                                        .purchase_date
                                                        .tr(),
                                                    style: fieldLabelTextStyle,
                                                    children: const <InlineSpan>[
                                                      kMandatoryField,
                                                    ],
                                                  ),
                                                ),
                                                suffixWidget: const Icon(
                                                  Icons.calendar_today_rounded,
                                                  color: kBlackColor,
                                                ),
                                                validator: (
                                                  String? value,
                                                ) =>
                                                    value.isBlank
                                                        ? LocaleKeys
                                                            .add_purchase_date
                                                            .tr()
                                                        : null,
                                              ),
                                            ),
                                            kHorizontalSpace,

                                            // Purchase time.
                                            Expanded(
                                              child: BorderlessTextField(
                                                enabled: false,
                                                initialValue: state
                                                        .purchasedTime
                                                        ?.formatDateToTime() ??
                                                    '',
                                                onTap: () async {
                                                  final DateTime? pickedTime =
                                                      await DateTimeHelper
                                                          .timeDialogPicker(
                                                    context: context,
                                                    title: LocaleKeys
                                                        .purchase_time
                                                        .tr(),
                                                    initialTime:
                                                        state.purchasedTime,
                                                  );
                                                  if (pickedTime != null) {
                                                    context
                                                        .read<
                                                            NewPurchaseCubit>()
                                                        .setPurchasedTime(
                                                          pickedTime,
                                                        );
                                                  }
                                                },
                                                labelWidget: RichText(
                                                  text: TextSpan(
                                                    text: LocaleKeys
                                                        .purchase_time
                                                        .tr(),
                                                    style: fieldLabelTextStyle,
                                                    children: const <InlineSpan>[
                                                      kMandatoryField,
                                                    ],
                                                  ),
                                                ),
                                                suffixWidget: const Icon(
                                                  Icons.access_time_outlined,
                                                  color: kBlackColor,
                                                ),
                                                validator: (
                                                  String? value,
                                                ) =>
                                                    value.isBlank
                                                        ? LocaleKeys
                                                            .add_purchase_time
                                                            .tr()
                                                        : null,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // Supplier name.
                                    Padding(
                                      padding: rowPadding,
                                      child: BlocBuilder<NewPurchaseCubit,
                                          NewPurchaseState>(
                                        buildWhen: (
                                          NewPurchaseState previous,
                                          NewPurchaseState current,
                                        ) =>
                                            previous.selectedSupplier !=
                                            current.selectedSupplier,
                                        builder: (
                                          BuildContext context,
                                          NewPurchaseState state,
                                        ) =>
                                            BorderlessTextField(
                                          focusNode: supplierNameFocusNode,
                                          controller: supplierNameController,
                                          textInputAction: TextInputAction.next,
                                          onEditingComplete: () =>
                                              supplierPhoneFocusNode
                                                  .requestFocus(),
                                          labelWidget: RichText(
                                            text: TextSpan(
                                              text:
                                                  LocaleKeys.supplier_name.tr(),
                                              style: fieldLabelTextStyle,
                                              children: const <InlineSpan>[
                                                kMandatoryField,
                                              ],
                                            ),
                                          ),
                                          onChanged: (String? value) => context
                                              .read<NewPurchaseCubit>()
                                              .setSupplierName(value),
                                          suffixWidget: (state
                                                      .selectedSupplier?.name)
                                                  .isBlank
                                              ? null
                                              : IconButton(
                                                  onPressed: () {
                                                    context
                                                        .read<
                                                            NewPurchaseCubit>()
                                                        .setSupplierName(null);
                                                    supplierNameController
                                                        .clear();
                                                  },
                                                  icon: const Icon(
                                                    Icons.close,
                                                    color: kDarkWhiteColor400,
                                                  ),
                                                ),
                                          validator: (String? value) =>
                                              value.isBlank
                                                  ? LocaleKeys.add_supplier_name
                                                      .tr()
                                                  : null,
                                        ),
                                      ),
                                    ),

                                    // Supplier phone number.
                                    Padding(
                                      padding: rowPadding,
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: BlocBuilder<NewPurchaseCubit,
                                            NewPurchaseState>(
                                          buildWhen: (
                                            NewPurchaseState previous,
                                            NewPurchaseState current,
                                          ) =>
                                              previous.selectedSupplier
                                                      ?.phoneNumber !=
                                                  current.selectedSupplier
                                                      ?.phoneNumber ||
                                              previous.isSupplierPhoneNumberValid !=
                                                  current
                                                      .isSupplierPhoneNumberValid ||
                                              previous.suppliers !=
                                                  current.suppliers,
                                          builder: (
                                            BuildContext context,
                                            NewPurchaseState state,
                                          ) {
                                            if (autoCompleteFieldKey
                                                    .currentState
                                                    ?.suggestions !=
                                                state.suppliers) {
                                              autoCompleteFieldKey.currentState
                                                  ?.updateSuggestions(
                                                state.suppliers,
                                              );
                                            }
                                            return CustomAutoCompleteTextField<
                                                Supplier?>(
                                              autoCompleteFieldKey:
                                                  autoCompleteFieldKey,
                                              isValid: state
                                                  .isSupplierPhoneNumberValid,
                                              maxLength: 9,
                                              errorText: LocaleKeys
                                                  .add_supplier_phone_number
                                                  .tr(),
                                              controller:
                                                  supplierPhoneController,
                                              errorTextDirection: isRtl
                                                  ? TextDirection.rtl
                                                  : null,
                                              suggestions: state.suppliers,
                                              textChanged: (String value) =>
                                                  context
                                                      .read<NewPurchaseCubit>()
                                                      .setSupplierPhoneNumber(
                                                        '+966$value',
                                                      ),
                                              focusNode: supplierPhoneFocusNode,
                                              textInputAction:
                                                  TextInputAction.next,
                                              keyboardType: TextInputType.phone,
                                              inputFormatters:
                                                  kPhoneNumberFormatter,
                                              itemSorter: (
                                                Supplier? a,
                                                Supplier? b,
                                              ) =>
                                                  a?.name == b?.name
                                                      ? 0
                                                      : (a?.name.length ?? 0) >
                                                              (b?.name.length ??
                                                                  0)
                                                          ? -1
                                                          : 1,
                                              itemSubmitted: (
                                                Supplier? value,
                                              ) {
                                                supplierPhoneController.text =
                                                    value?.phoneNumber
                                                            .substring(4) ??
                                                        '';
                                                supplierNameController.text =
                                                    value?.name ?? '';

                                                context
                                                    .read<NewPurchaseCubit>()
                                                    .setSupplier(value);

                                                invoiceNumberFocusNode
                                                    .requestFocus();

                                                return value;
                                              },
                                              itemFilter: (
                                                Supplier? suggestion,
                                                String input,
                                              ) {
                                                final String namePattern =
                                                    (suggestion?.name ?? '')
                                                        .toLowerCase();
                                                final String
                                                    phoneNumberPattern =
                                                    (suggestion?.phoneNumber ??
                                                            '')
                                                        .toLowerCase();
                                                input = input.toLowerCase();

                                                logger.i(
                                                  'Supplier suggestion: $suggestion',
                                                );

                                                return namePattern
                                                        .contains(input) ||
                                                    phoneNumberPattern
                                                        .contains(input);
                                              },
                                              itemBuilder: (
                                                BuildContext context,
                                                Supplier? suggestion,
                                              ) =>
                                                  Directionality(
                                                textDirection:
                                                    TextDirection.ltr,
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 12,
                                                    horizontal: 18,
                                                  ),
                                                  child: RichText(
                                                    textDirection:
                                                        TextDirection.ltr,
                                                    textAlign: TextAlign.left,
                                                    text: TextSpan(
                                                      style:
                                                          textTheme.bodyLarge,
                                                      children: <TextSpan>[
                                                        TextSpan(
                                                          text: suggestion
                                                                  ?.phoneNumber
                                                                  .formatPhoneNumber ??
                                                              '',
                                                        ),
                                                        TextSpan(
                                                          text: (suggestion
                                                                      ?.phoneNumber
                                                                      .isNotBlank ??
                                                                  false)
                                                              ? ' | '
                                                              : '',
                                                        ),
                                                        TextSpan(
                                                          text: suggestion
                                                                  ?.name ??
                                                              '',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              labelWidget: RichText(
                                                text: TextSpan(
                                                  text: LocaleKeys
                                                      .supplier_phone_number
                                                      .tr(),
                                                  style: fieldLabelTextStyle,
                                                  children: const <InlineSpan>[
                                                    kMandatoryField,
                                                  ],
                                                ),
                                              ),
                                              prefixWidget: Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                  0,
                                                  8,
                                                  8,
                                                  8,
                                                ),
                                                child: IntrinsicHeight(
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: <Widget>[
                                                      const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                          left: 6.0,
                                                        ),
                                                        child: Flag.fromString(
                                                          'SA',
                                                          height: 16,
                                                          width: 24,
                                                          fit: BoxFit.fill,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 8.0,
                                                        ),
                                                        child: Text(
                                                          '+966',
                                                          style: textTheme
                                                              .labelLarge
                                                              ?.copyWith(
                                                            color: kBlackColor,
                                                          ),
                                                        ),
                                                      ),
                                                      const VerticalDivider(
                                                        width: 3,
                                                        endIndent: 0,
                                                        indent: 8,
                                                        color: kBlackColor,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              suffixWidget: (state
                                                          .selectedSupplier
                                                          ?.phoneNumber)
                                                      .isBlank
                                                  ? null
                                                  : IconButton(
                                                      onPressed: () {
                                                        context
                                                            .read<
                                                                NewPurchaseCubit>()
                                                            .setSupplierPhoneNumber(
                                                              null,
                                                            );
                                                        supplierPhoneController
                                                            .clear();
                                                      },
                                                      icon: const Icon(
                                                        Icons.close,
                                                        color:
                                                            kDarkWhiteColor400,
                                                      ),
                                                    ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),

                                    // Invoice number.
                                    Padding(
                                      padding: rowPadding,
                                      child: BlocBuilder<NewPurchaseCubit,
                                          NewPurchaseState>(
                                        buildWhen: (
                                          NewPurchaseState previous,
                                          NewPurchaseState current,
                                        ) =>
                                            previous.invoiceNumber !=
                                            current.invoiceNumber,
                                        builder: (
                                          BuildContext context,
                                          NewPurchaseState state,
                                        ) =>
                                            BorderlessTextField(
                                          controller: invoiceNumberController,
                                          focusNode: invoiceNumberFocusNode,
                                          labelWidget: RichText(
                                            text: TextSpan(
                                              text: LocaleKeys
                                                  .invoice_number_from_the_supplier
                                                  .tr(),
                                              style: fieldLabelTextStyle,
                                            ),
                                          ),
                                          onChanged: (String? value) => context
                                              .read<NewPurchaseCubit>()
                                              .setInvoiceNumber(
                                                value,
                                              ),
                                          suffixWidget: state
                                                  .invoiceNumber.isBlank
                                              ? null
                                              : IconButton(
                                                  onPressed: () => context
                                                      .read<NewPurchaseCubit>()
                                                      .setInvoiceNumber(
                                                        null,
                                                      ),
                                                  icon: const Icon(
                                                    Icons.close,
                                                    color: kDarkWhiteColor400,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),

                                    // Invoice category.
                                    Padding(
                                      padding: rowPadding.copyWith(top: 16),
                                      child: RichText(
                                        text: TextSpan(
                                          text:
                                              LocaleKeys.invoice_category.tr(),
                                          style: textTheme.titleMedium,
                                          children: const <InlineSpan>[
                                            kMandatoryField,
                                          ],
                                        ),
                                      ),
                                    ),

                                    // Categories
                                    Padding(
                                      padding: rowPadding,
                                      child: BlocBuilder<NewPurchaseCubit,
                                          NewPurchaseState>(
                                        buildWhen: (
                                          NewPurchaseState previous,
                                          NewPurchaseState current,
                                        ) =>
                                            previous.purchaseCategory !=
                                            current.purchaseCategory,
                                        builder: (
                                          BuildContext context,
                                          NewPurchaseState state,
                                        ) =>
                                            Wrap(
                                          direction: Axis.horizontal,
                                          children: allPurchaseCategories.map((
                                            String category,
                                          ) {
                                            final bool isSelected = category ==
                                                state.purchaseCategory;
                                            return GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () => context
                                                  .read<NewPurchaseCubit>()
                                                  .setPurchaseCategory(
                                                    category,
                                                  ),
                                              child: Container(
                                                margin:
                                                    const EdgeInsetsDirectional
                                                        .only(
                                                  bottom: 12.0,
                                                  end: 8,
                                                ),
                                                decoration: kContainerDecoration
                                                    .copyWith(
                                                  color: isSelected
                                                      ? kPrimaryColor100
                                                      : kWhiteColor,
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? kPrimaryColor
                                                        : kWhiteColor200,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    // CheckBox widget
                                                    OutlineRadioButton<String>(
                                                      value: category,
                                                      groupValue: state
                                                          .purchaseCategory,
                                                      onChanged: (
                                                        String? value,
                                                      ) =>
                                                          context
                                                              .read<
                                                                  NewPurchaseCubit>()
                                                              .setPurchaseCategory(
                                                                value,
                                                              ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsetsDirectional
                                                              .only(end: 8.0),
                                                      child: Text(
                                                        category.tr(),
                                                        style: textTheme
                                                            .titleMedium
                                                            ?.copyWith(
                                                          color:
                                                              kDarkWhiteColor500,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ),

                                    // Purchase for who title.
                                    // Padding(
                                    //   padding: rowPadding.copyWith(
                                    //     bottom: 16,
                                    //   ),
                                    //   child: RichText(
                                    //     text: TextSpan(
                                    //       text:
                                    //           LocaleKeys.purchase_for_who.tr(),
                                    //       style: textTheme.titleMedium,
                                    //       children: const <InlineSpan>[
                                    //         kMandatoryField,
                                    //       ],
                                    //     ),
                                    //   ),
                                    // ),

                                    // Users list.
                                    // SizedBox(
                                    //   height: 110,
                                    //   child: BlocBuilder<NewPurchaseCubit,
                                    //       NewPurchaseState>(
                                    //     buildWhen: (
                                    //       NewPurchaseState previous,
                                    //       NewPurchaseState current,
                                    //     ) =>
                                    //         previous.users != current.users,
                                    //     builder: (
                                    //       BuildContext context,
                                    //       NewPurchaseState state,
                                    //     ) =>
                                    //         ListView(
                                    //       padding: const EdgeInsets.symmetric(
                                    //         horizontal: 16,
                                    //       ),
                                    //       scrollDirection: Axis.horizontal,
                                    //       shrinkWrap: true,
                                    //       children: <Widget>[
                                    //         // Salon
                                    //         SmallSpecialistCard(
                                    //           specialist: salonOwner,
                                    //           isSalon: true,
                                    //           isSelected: state.users
                                    //               .contains(salonOwner),
                                    //           onTap: () => context
                                    //               .read<NewPurchaseCubit>()
                                    //               .onSelectUser(
                                    //                 salonOwner,
                                    //               ),
                                    //         ),
                                    //
                                    //         ...users.map(
                                    //           (User user) =>
                                    //               SmallSpecialistCard(
                                    //             specialist: user,
                                    //             isSelected:
                                    //                 state.users.contains(
                                    //               user,
                                    //             ),
                                    //             onTap: () => context
                                    //                 .read<NewPurchaseCubit>()
                                    //                 .onSelectUser(
                                    //                   user,
                                    //                 ),
                                    //           ),
                                    //         ),
                                    //       ],
                                    //     ),
                                    //   ),
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Next button.
                          Padding(
                            padding: rowPadding,
                            child:
                                BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                              builder: (
                                BuildContext context,
                                NewPurchaseState state,
                              ) =>
                                  Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 16,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {
                                      // Validate the form.
                                      bool isFormValid = true;
                                      final String? supplierPhoneNumber =
                                          state.selectedSupplier?.phoneNumber;

                                      if (supplierPhoneNumber.isBlank ||
                                          (supplierPhoneNumber?.length ?? 0) <
                                              13) {
                                        isFormValid = false;
                                        context
                                            .read<NewPurchaseCubit>()
                                            .setSupplierPhoneNumberValidation(
                                              false,
                                            );
                                      } else {
                                        context
                                            .read<NewPurchaseCubit>()
                                            .setSupplierPhoneNumberValidation(
                                              true,
                                            );
                                      }

                                      if (!(invoiceFrom.currentState
                                              ?.validate() ??
                                          true)) {
                                        isFormValid = false;
                                      } else if (state.purchaseCategory ==
                                              null ||
                                          state.beneficiaries.isEmpty) {
                                        // Don't showing the snackbar if the form is not valid.
                                        if (!isFormValid) return;

                                        isFormValid = false;
                                        CustomSnackBar.warning(
                                          context,
                                          message: LocaleKeys
                                              .please_fill_out_the_form
                                              .tr(),
                                        );
                                      }
                                      if (isFormValid) {
                                        context
                                            .read<NewPurchaseCubit>()
                                            .setActiveIndex(1);
                                        animatedJumpToPage(1);
                                      }
                                    },
                                    child:
                                        Text(LocaleKeys.adding_products.tr()),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2.2. Products.
                    Padding(
                      padding: pagePadding,
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen: (
                          NewPurchaseState previous,
                          NewPurchaseState current,
                        ) =>
                            previous.products != current.products,
                        builder: (
                          BuildContext context,
                          NewPurchaseState state,
                        ) =>
                            Column(
                          children: <Widget>[
                            if (state.products.isNotEmpty)
                              Padding(
                                padding: rowPadding,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.products.tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      '${state.products.length} ${LocaleKeys.product.tr()}',
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: kDarkWhiteColor500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            // Form
                            Expanded(
                              child: ListView(
                                // mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (state.products.isEmpty) ...<Widget>[
                                    Image.asset(
                                      AppStrings.offlineShop,
                                      width: 150,
                                      height: 150,
                                    ),
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8.0,
                                          top: 16,
                                        ),
                                        child: Text(
                                          LocaleKeys
                                              .there_are_no_products_currently
                                              .tr(),
                                          style:
                                              textTheme.headlineSmall?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: Text(
                                        LocaleKeys.no_products_have_been_added
                                            .tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                    ),
                                  ] else
                                    Padding(
                                      padding: rowPadding,
                                      child: ResponsiveGridListBuilder(
                                        // shrinkWrap: true,
                                        // physics:
                                        // const NeverScrollableScrollPhysics(),
                                        minItemWidth: kMinItemWidthRGL,
                                        maxItemsPerRow: kMaxItemsPerRowRGL,
                                        // verticalGridSpacing:
                                        //     kVerticalGridSpacingRGL,
                                        // verticalGridMargin: kVerticalGridMargin,
                                        // horizontalGridMargin:
                                        //     kHorizontalGridSpacingRGL,
                                        gridItems: state.products
                                            .map(
                                              (
                                                Product product,
                                              ) =>
                                                  ProductCard(
                                                product: product,
                                                onRemove: () => context
                                                    .read<NewPurchaseCubit>()
                                                    .removeProduct(
                                                      product,
                                                    ),
                                                onPress: () => newProductSheet(
                                                  context: context,
                                                  index: state.products.indexOf(
                                                    product,
                                                  ),
                                                  product: product,
                                                  initProductName: product.name,
                                                  productPrice: product.cost,
                                                  productQuantity:
                                                      product.quantity,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        builder: (
                                          BuildContext context,
                                          List<Widget> children,
                                        ) =>
                                            Column(
                                          children: children,
                                        ),
                                      ),
                                    ),

                                  // Add product button.
                                  Padding(
                                    padding: rowPadding.copyWith(top: 20),
                                    child: BlocBuilder<NewPurchaseCubit,
                                        NewPurchaseState>(
                                      builder: (
                                        BuildContext context,
                                        NewPurchaseState state,
                                      ) =>
                                          GestureDetector(
                                        onTap: () => newProductSheet(
                                          context: context,
                                        ),
                                        child: DottedBorder(
                                          borderType: BorderType.RRect,
                                          radius: const Radius.circular(
                                            kRadius,
                                          ),
                                          dashPattern: const <double>[
                                            8,
                                            10,
                                          ],
                                          color: kWhiteColor300,
                                          child: SizedBox(
                                            width: size.width,
                                            height: 60,
                                            child: Center(
                                              child: Text(
                                                LocaleKeys.add_new_product.tr(),
                                                style: textTheme.titleLarge
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor500,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Next button.
                            Padding(
                              padding: rowPadding,
                              child: BlocBuilder<NewPurchaseCubit,
                                  NewPurchaseState>(
                                builder: (
                                  BuildContext context,
                                  NewPurchaseState state,
                                ) =>
                                    Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 16,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: () {
                                      // Validate the form.
                                      if (state.products.isEmpty) {
                                        CustomSnackBar.warning(
                                          context,
                                          message: LocaleKeys
                                              .please_add_products_to_the_invoice
                                              .tr(),
                                        );
                                        return;
                                      }

                                      context
                                          .read<NewPurchaseCubit>()
                                          .setActiveIndex(2);
                                      animatedJumpToPage(
                                        2,
                                      );
                                    },
                                    child: Text(LocaleKeys.next.tr()),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2.3. The payments.
                    Padding(
                      padding: pagePadding,
                      child: Stack(
                        children: <Widget>[
                          // Form
                          ListView(
                            padding: rowPadding,
                            children: <Widget>[
                              // Payment method title
                              Text(
                                LocaleKeys.payment_method.tr(),
                                style: textTheme.titleMedium,
                              ),

                              // Payments
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: SizedBox(
                                  height: 60,
                                  child: BlocBuilder<NewPurchaseCubit,
                                      NewPurchaseState>(
                                    buildWhen: (
                                      NewPurchaseState previous,
                                      NewPurchaseState current,
                                    ) =>
                                        previous.paymentMethod !=
                                        current.paymentMethod,
                                    builder: (
                                      BuildContext context,
                                      NewPurchaseState state,
                                    ) =>
                                        ListView(
                                      scrollDirection: Axis.horizontal,
                                      children: PaymentMethod.values.map((
                                        PaymentMethod paymentMethod,
                                      ) {
                                        final bool isSelected = paymentMethod ==
                                            state.paymentMethod;
                                        return GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            // Reset all data
                                            cashController.clear();
                                            creditController.clear();

                                            context
                                                .read<NewPurchaseCubit>()
                                                .selectPaymentMethod(
                                                  paymentMethod,
                                                );
                                          },
                                          child: Container(
                                            margin: const EdgeInsetsDirectional
                                                .only(
                                              bottom: 12.0,
                                              end: 8,
                                            ),
                                            decoration:
                                                kContainerDecoration.copyWith(
                                              color: isSelected
                                                  ? kPrimaryColor100
                                                  : kWhiteColor,
                                              border: Border.all(
                                                color: isSelected
                                                    ? kPrimaryColor
                                                    : kWhiteColor200,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                // CheckBox widget
                                                OutlineRadioButton<
                                                    PaymentMethod>(
                                                  value: paymentMethod,
                                                  groupValue:
                                                      state.paymentMethod,
                                                  onChanged: (
                                                    PaymentMethod?
                                                        paymentMethod,
                                                  ) =>
                                                      paymentMethod == null
                                                          ? null
                                                          : context
                                                              .read<
                                                                  NewPurchaseCubit>()
                                                              .selectPaymentMethod(
                                                                paymentMethod,
                                                              ),
                                                ),

                                                Padding(
                                                  padding:
                                                      const EdgeInsetsDirectional
                                                          .only(
                                                    end: 8.0,
                                                  ),
                                                  child: Text(
                                                    paymentMethod.name.tr(),
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ),

                              // Cost and discount table
                              BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                                buildWhen: (
                                  NewPurchaseState previous,
                                  NewPurchaseState current,
                                ) =>
                                    previous.credit != current.credit ||
                                    previous.cash != current.cash ||
                                    previous.products != current.products,
                                builder: (
                                  BuildContext context,
                                  NewPurchaseState state,
                                ) {
                                  final double cash = state.cash;
                                  final double credit = state.credit;
                                  return Column(
                                    children: <Widget>[
                                      Container(
                                        decoration: kContainerDecoration,
                                        padding: rowPadding,
                                        child: Column(
                                          children: <Widget>[
                                            // Price row
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: <Widget>[
                                                Text(
                                                  LocaleKeys.price.tr(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                  ),
                                                ),
                                                Text(
                                                  '${state.cost.toCurrency} ${LocaleKeys.sar.tr()}',
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                  ),
                                                ),
                                              ],
                                            ),

                                            // Discount row
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: <Widget>[
                                                Text(
                                                  LocaleKeys.discount.tr(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                  ),
                                                ),
                                                Text(
                                                  '${(state.cost - (cash + credit == 0 ? state.cost : (cash + credit))).toCurrency} ${LocaleKeys.sar.tr()}',
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      kVerticalSpace,

                                      // Cost field
                                      // Total cost editing. Contains:
                                      // 1. Cash field.
                                      // 2. Credit field.
                                      Form(
                                        key: costForm,
                                        child: BlocBuilder<NewPurchaseCubit,
                                            NewPurchaseState>(
                                          buildWhen: (
                                            NewPurchaseState previous,
                                            NewPurchaseState current,
                                          ) =>
                                              previous.paymentMethod !=
                                                  current.paymentMethod ||
                                              previous.credit !=
                                                  current.credit ||
                                              previous.cash != current.cash,
                                          builder: (
                                            BuildContext context,
                                            NewPurchaseState state,
                                          ) {
                                            final double actualPrice =
                                                state.cost;
                                            return Center(
                                              child: state.paymentMethod
                                                      .isCashAndCredit
                                                  ? Row(
                                                      children: <Widget>[
                                                        // Cash
                                                        Expanded(
                                                          flex: 1,
                                                          child:
                                                              BorderlessTextField(
                                                            controller:
                                                                cashController,
                                                            inputFormatters:
                                                                kPriceFormatter,
                                                            labelWidget:
                                                                RichText(
                                                              text: TextSpan(
                                                                children: <InlineSpan>[
                                                                  TextSpan(
                                                                    text: LocaleKeys
                                                                        .cash
                                                                        .tr(),
                                                                    style: textTheme
                                                                        .titleMedium
                                                                        ?.copyWith(
                                                                      color:
                                                                          kDarkWhiteColor500,
                                                                    ),
                                                                  ),
                                                                  kMandatoryField,
                                                                ],
                                                              ),
                                                            ),
                                                            suffixWidget: Text(
                                                              LocaleKeys.sar
                                                                  .tr(),
                                                              style: textTheme
                                                                  .titleMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kDarkWhiteColor500,
                                                              ),
                                                            ),
                                                            keyboardType:
                                                                const TextInputType
                                                                    .numberWithOptions(
                                                              decimal: true,
                                                            ),
                                                            textInputAction:
                                                                TextInputAction
                                                                    .next,
                                                            onEditingComplete:
                                                                () {
                                                              creditNode
                                                                  .requestFocus();
                                                            },
                                                            onChanged:
                                                                (String value) {
                                                              final double
                                                                  cashValue =
                                                                  double.tryParse(
                                                                        value,
                                                                      ) ??
                                                                      0;
                                                              if ((cashValue +
                                                                      state
                                                                          .credit) >
                                                                  actualPrice) {
                                                                cashController
                                                                    .text = (actualPrice -
                                                                        state
                                                                            .credit)
                                                                    .toString();
                                                                context
                                                                    .read<
                                                                        NewPurchaseCubit>()
                                                                    .updateCash(
                                                                      actualPrice -
                                                                          state
                                                                              .credit,
                                                                    );
                                                              } else {
                                                                context
                                                                    .read<
                                                                        NewPurchaseCubit>()
                                                                    .updateCash(
                                                                      cashValue,
                                                                    );
                                                              }
                                                            },
                                                            validator: (
                                                              String? value,
                                                            ) =>
                                                                FormValidator
                                                                    .required(
                                                              value,
                                                              LocaleKeys
                                                                  .enter_total_cash_cost
                                                                  .tr(),
                                                            ),
                                                          ),
                                                        ),
                                                        kHorizontalSpace,

                                                        // Credit
                                                        Expanded(
                                                          flex: 1,
                                                          child:
                                                              BorderlessTextField(
                                                            focusNode:
                                                                creditNode,
                                                            inputFormatters:
                                                                kPriceFormatter,
                                                            controller:
                                                                creditController,
                                                            labelWidget:
                                                                RichText(
                                                              text: TextSpan(
                                                                children: <InlineSpan>[
                                                                  TextSpan(
                                                                    text: LocaleKeys
                                                                        .credit
                                                                        .tr(),
                                                                    style: textTheme
                                                                        .titleMedium
                                                                        ?.copyWith(
                                                                      color:
                                                                          kDarkWhiteColor500,
                                                                    ),
                                                                  ),
                                                                  kMandatoryField,
                                                                ],
                                                              ),
                                                            ),
                                                            suffixWidget: Text(
                                                              LocaleKeys.sar
                                                                  .tr(),
                                                              style: textTheme
                                                                  .titleMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kDarkWhiteColor500,
                                                              ),
                                                            ),
                                                            keyboardType:
                                                                const TextInputType
                                                                    .numberWithOptions(
                                                              decimal: true,
                                                            ),
                                                            onChanged:
                                                                (String value) {
                                                              final double
                                                                  creditValue =
                                                                  double.tryParse(
                                                                        value,
                                                                      ) ??
                                                                      0;

                                                              if ((state.cash +
                                                                      creditValue) >
                                                                  actualPrice) {
                                                                creditController
                                                                    .text = (actualPrice -
                                                                        state
                                                                            .cash)
                                                                    .toString();

                                                                context
                                                                    .read<
                                                                        NewPurchaseCubit>()
                                                                    .updateCredit(
                                                                      actualPrice -
                                                                          state
                                                                              .cash,
                                                                    );
                                                              } else {
                                                                context
                                                                    .read<
                                                                        NewPurchaseCubit>()
                                                                    .updateCredit(
                                                                      creditValue,
                                                                    );
                                                              }
                                                            },
                                                            validator: (
                                                              String? value,
                                                            ) =>
                                                                FormValidator
                                                                    .required(
                                                              value,
                                                              LocaleKeys
                                                                  .enter_total_credit_cost
                                                                  .tr(),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : BorderlessTextField(
                                                      controller:
                                                          creditController,
                                                      labelWidget: RichText(
                                                        text: TextSpan(
                                                          children: <InlineSpan>[
                                                            TextSpan(
                                                              text: LocaleKeys
                                                                  .amount_paid
                                                                  .tr(),
                                                              style: textTheme
                                                                  .titleMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kDarkWhiteColor500,
                                                              ),
                                                            ),
                                                            kMandatoryField,
                                                          ],
                                                        ),
                                                      ),
                                                      onChanged:
                                                          (String value) {
                                                        final double
                                                            creditValue =
                                                            double.tryParse(
                                                                  value,
                                                                ) ??
                                                                0;

                                                        if ((state.cash +
                                                                creditValue) >
                                                            actualPrice) {
                                                          creditController
                                                                  .text =
                                                              (actualPrice -
                                                                      state
                                                                          .cash)
                                                                  .toString();

                                                          context
                                                              .read<
                                                                  NewPurchaseCubit>()
                                                              .updateCredit(
                                                                actualPrice -
                                                                    state.cash,
                                                              );
                                                        } else {
                                                          context
                                                              .read<
                                                                  NewPurchaseCubit>()
                                                              .updateCredit(
                                                                creditValue,
                                                              );
                                                        }
                                                      },
                                                      keyboardType:
                                                          const TextInputType
                                                              .numberWithOptions(
                                                        decimal: true,
                                                      ),
                                                      suffixWidget: Text(
                                                        LocaleKeys.sar.tr(),
                                                        style: textTheme
                                                            .titleMedium
                                                            ?.copyWith(
                                                          color:
                                                              kDarkWhiteColor500,
                                                        ),
                                                      ),
                                                      inputFormatters:
                                                          kPriceFormatter,
                                                      validator: (
                                                        String? value,
                                                      ) =>
                                                          FormValidator
                                                              .required(
                                                        value,
                                                        LocaleKeys
                                                            .enter_total_invoice_cost
                                                            .tr(),
                                                      ),
                                                    ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),

                          // Next button.
                          Padding(
                            padding: rowPadding,
                            child:
                                BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                              builder: (
                                BuildContext context,
                                NewPurchaseState state,
                              ) =>
                                  IndicatorButton(
                                onPressed: () async {
                                  if (!appServices.isFunctionAccessible(
                                    context: context,
                                    showSheet: true,
                                    action: FunctionAction.addPurchase,
                                  )) {
                                    return;
                                  }

                                  if (costForm.currentState?.validate() ??
                                      false) {
                                    await context
                                        .read<NewPurchaseCubit>()
                                        .createPurchase(
                                          userId: currentUser.id ?? '',
                                          salonId: salon.id ?? '',
                                        )
                                        .then(
                                          (
                                            Either<ApiException, Purchase>
                                                value,
                                          ) =>
                                              value.fold(
                                            (ApiException l) =>
                                                CustomSnackBar.error(
                                              context,
                                              message: l.message,
                                            ),
                                            (Purchase r) {
                                              onPurchaseAdded?.call(r);

                                              CustomSnackBar.successful(
                                                context,
                                                message: LocaleKeys
                                                    .the_new_purchase_invoice_successfully_saved
                                                    .tr(),
                                              );
                                              appRouter.popUntilRouteWithName(
                                                PurchasesManagementRoute.name,
                                              );
                                            },
                                          ),
                                        );
                                  }
                                },
                                isLoading: state.requestStatus.isLoading,
                                alignment: Alignment.bottomCenter,
                                text: LocaleKeys.confirm.tr(),
                                onLoadingText: LocaleKeys.confirming.tr(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
