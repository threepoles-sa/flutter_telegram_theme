import 'package:another_stepper/another_stepper.dart';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase_category.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/cubit/new_purchase_cubit.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';
import 'package:salon_template/widgets/product_card.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';

@RoutePage()
class NewPurchaseView extends StatelessWidget {
  const NewPurchaseView({super.key});

  Widget getStepIndicator(bool isActive) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? kGreenColor : kPrimaryColor,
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
    final String languageCode = context.languageCode;
    final TextStyle? fieldLabelTextStyle =
        textTheme.titleSmall?.copyWith(color: kDarkWhiteColor400);
    const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: 0.0);
    const EdgeInsets rowPadding =
        EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0);
    const List<User> users = <User>[
      User(name: 'User1', nationality: 'EG'),
      User(
        name: 'User2',
        nationality: 'SA',
      ),
      User(
        name: 'User11',
      ),
      User(name: 'User3'),
    ];
    const List<PurchaseCategory> purchasesInvoiceCategories =
        <PurchaseCategory>[
      PurchaseCategory(
        arName: 'عامة',
        enName: 'Public',
        icon: Icons.public,
      ),
      PurchaseCategory(
        arName: 'مياه',
        enName: 'Water',
        icon: Icons.water_drop,
      ),
      PurchaseCategory(
        arName: 'كهرباء',
        enName: 'Electric',
        icon: Icons.electric_bolt,
      ),
    ];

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

    void animatedJumpToPage(int page) => pageController.animateToPage(
          page,
          duration: kThemeAnimationDuration,
          curve: Curves.easeInOut,
        );

    return Container(
      decoration: kLinearGradientDecorationBrighter,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.adding_purchase.tr()),
        ),
        body: BlocProvider<NewPurchaseCubit>(
          create: (BuildContext context) => NewPurchaseCubit(),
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
                        appRouter.pop();
                      } else {
                        context
                            .read<NewPurchaseCubit>()
                            .setActiveIndex(state.activeIndex - 1);
                        animatedJumpToPage(state.activeIndex - 1);
                      }
                    },
                    child: AnotherStepper(
                      stepperDirection: Axis.horizontal,
                      activeIndex: state.activeIndex + 1,
                      activeBarColor: kGreenColor,
                      inverted: true,
                      inActiveBarColor: kPrimaryColor,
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
                      child: Stack(
                        children: <Widget>[
                          // Form
                          ListView(
                            padding: const EdgeInsets.only(bottom: 120),
                            children: <Widget>[
                              // Date & Time of purchase.
                              Padding(
                                padding: rowPadding,
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: BorderlessTextField(
                                        labelWidget: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys.purchase_date.tr(),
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
                                      ),
                                    ),
                                    kHorizontalSpace,
                                    Expanded(
                                      child: BorderlessTextField(
                                        labelWidget: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys.purchase_time.tr(),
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
                                      ),
                                    ),
                                  ],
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
                                      previous.supplierName !=
                                      current.supplierName,
                                  builder: (
                                    BuildContext context,
                                    NewPurchaseState state,
                                  ) =>
                                      BorderlessTextField(
                                    focusNode: supplierNameFocusNode,
                                    controller: supplierNameController,
                                    textInputAction: TextInputAction.next,
                                    onEditingComplete: () =>
                                        supplierPhoneFocusNode.requestFocus(),
                                    labelWidget: RichText(
                                      text: TextSpan(
                                        text: LocaleKeys.supplier_name.tr(),
                                        style: fieldLabelTextStyle,
                                        children: const <InlineSpan>[
                                          kMandatoryField,
                                        ],
                                      ),
                                    ),
                                    onChanged: (String? value) => context
                                        .read<NewPurchaseCubit>()
                                        .setSupplierName(value),
                                    suffixWidget: state.supplierName.isBlank
                                        ? null
                                        : IconButton(
                                            onPressed: () {
                                              context
                                                  .read<NewPurchaseCubit>()
                                                  .setSupplierName(null);
                                              supplierNameController.clear();
                                            },
                                            icon: const Icon(
                                              Icons.close,
                                              color: kDarkWhiteColor400,
                                            ),
                                          ),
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
                                        previous.supplierPhoneNumber !=
                                        current.supplierPhoneNumber,
                                    builder: (
                                      BuildContext context,
                                      NewPurchaseState state,
                                    ) =>
                                        BorderlessTextField(
                                      controller: supplierPhoneController,
                                      focusNode: supplierPhoneFocusNode,
                                      textInputAction: TextInputAction.next,
                                      onEditingComplete: () =>
                                          invoiceNumberFocusNode.requestFocus(),
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: kPhoneNumberFormatter,
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          text: LocaleKeys.supplier_phone_number
                                              .tr(),
                                          style: fieldLabelTextStyle,
                                          children: const <InlineSpan>[
                                            kMandatoryField,
                                          ],
                                        ),
                                      ),
                                      onChanged: (String? value) => context
                                          .read<NewPurchaseCubit>()
                                          .setSupplierPhoneNumber(value),
                                      prefixWidget: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          0,
                                          8,
                                          8,
                                          8,
                                        ),
                                        child: IntrinsicHeight(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              const Padding(
                                                padding:
                                                    EdgeInsets.only(left: 6.0),
                                                child: Flag.fromString(
                                                  'SA',
                                                  height: 16,
                                                  width: 24,
                                                  fit: BoxFit.fill,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8.0,
                                                ),
                                                child: Text(
                                                  '+966',
                                                  style: textTheme.labelLarge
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
                                      suffixWidget: state
                                              .supplierPhoneNumber.isBlank
                                          ? null
                                          : IconButton(
                                              onPressed: () {
                                                context
                                                    .read<NewPurchaseCubit>()
                                                    .setSupplierPhoneNumber(
                                                      null,
                                                    );
                                                supplierPhoneController.clear();
                                              },
                                              icon: const Icon(
                                                Icons.close,
                                                color: kDarkWhiteColor400,
                                              ),
                                            ),
                                    ),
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
                                    labelWidget: RichText(
                                      text: TextSpan(
                                        text: LocaleKeys
                                            .invoice_number_from_the_supplier
                                            .tr(),
                                        style: fieldLabelTextStyle,
                                        children: const <InlineSpan>[
                                          kMandatoryField,
                                        ],
                                      ),
                                    ),
                                    onChanged: (String? value) => context
                                        .read<NewPurchaseCubit>()
                                        .setInvoiceNumber(value),
                                    suffixWidget: state.invoiceNumber.isBlank
                                        ? null
                                        : IconButton(
                                            onPressed: () => context
                                                .read<NewPurchaseCubit>()
                                                .setInvoiceNumber(null),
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
                                    text: LocaleKeys.invoice_category.tr(),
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
                                    children: purchasesInvoiceCategories
                                        .map((PurchaseCategory category) {
                                      final bool isSelected =
                                          category == state.purchaseCategory;
                                      return GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => isSelected
                                            ? context
                                                .read<NewPurchaseCubit>()
                                                .setPurchaseCategory(null)
                                            : context
                                                .read<NewPurchaseCubit>()
                                                .setPurchaseCategory(category),
                                        child: Container(
                                          margin:
                                              const EdgeInsetsDirectional.only(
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
                                                  PurchaseCategory>(
                                                value: category,
                                                groupValue:
                                                    state.purchaseCategory,
                                                onChanged: (
                                                  PurchaseCategory? value,
                                                ) =>
                                                    isSelected
                                                        ? context
                                                            .read<
                                                                NewPurchaseCubit>()
                                                            .setPurchaseCategory(
                                                              null,
                                                            )
                                                        : context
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
                                                  category.name(
                                                    languageCode,
                                                  ),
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

                              // Purchase for who
                              Padding(
                                padding: rowPadding.copyWith(bottom: 16),
                                child: RichText(
                                  text: TextSpan(
                                    text: LocaleKeys.purchase_for_who.tr(),
                                    style: textTheme.titleMedium,
                                    children: const <InlineSpan>[
                                      kMandatoryField,
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(
                                height: 110,
                                child: BlocBuilder<NewPurchaseCubit,
                                    NewPurchaseState>(
                                  buildWhen: (
                                    NewPurchaseState previous,
                                    NewPurchaseState current,
                                  ) =>
                                      previous.users != current.users,
                                  builder: (
                                    BuildContext context,
                                    NewPurchaseState state,
                                  ) =>
                                      ListView(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    children: users
                                        .map(
                                          (User user) => SmallSpecialistCard(
                                            specialist: user,
                                            isSelected:
                                                state.users.contains(user),
                                            onTap: () => context
                                                .read<NewPurchaseCubit>()
                                                .onSelectUser(user),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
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
                                  Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: ElevatedButton(
                                    onPressed: () {
                                      context
                                          .read<NewPurchaseCubit>()
                                          .setActiveIndex(1);
                                      animatedJumpToPage(
                                        1,
                                      );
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
                      child: Stack(
                        children: <Widget>[
                          // Form
                          ListView(
                            children: <Widget>[
                              // Products title and counter
                              const Padding(
                                padding: rowPadding,
                                child: Row(),
                              ),

                              // Products list.
                              BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                                buildWhen: (
                                  NewPurchaseState previous,
                                  NewPurchaseState current,
                                ) =>
                                    previous.products != current.products,
                                builder: (
                                  BuildContext context,
                                  NewPurchaseState state,
                                ) =>
                                    state.products.isEmpty
                                        ? Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Image.asset(
                                                AppStrings.offlineShop,
                                                width: 80,
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    bottom: 8.0, top: 16,),
                                                child: Text(
                                                  LocaleKeys
                                                      .there_are_no_products_currently
                                                      .tr(),
                                                  style: textTheme.headlineSmall
                                                      ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,),
                                                ),
                                              ),
                                              Text(
                                                LocaleKeys
                                                    .no_products_have_been_added
                                                    .tr(),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor500,
                                                ),
                                              ),
                                            ],
                                          )
                                        : ListView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: state.products.length,
                                            itemBuilder: (
                                              BuildContext context,
                                              int index,
                                            ) {
                                              final Product product =
                                                  state.products[index];
                                              return ProductCard(
                                                product: product,
                                                onPress: () {},
                                              );
                                            },
                                          ),
                              ),

                              // Add product button.
                              Padding(
                                padding: rowPadding.copyWith(top: 20),
                                child:
                                BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                                  builder: (BuildContext context , NewPurchaseState state) => GestureDetector(
                                      onTap: () {
                                        Product? product;
                                        CustomBottomSheet.show(
                                          context,
                                          title: LocaleKeys.adding_products.tr(),
                                          height: size.height * 0.7,
                                          onConfirm: () {},
                                          widget: Padding(
                                            padding:
                                                const EdgeInsets.only(top: 14.0),
                                            child: StatefulBuilder(
                                              builder:
                                                  (BuildContext context, state) =>
                                                      ListView(
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys.the_purchased_product
                                                        .tr(),
                                                    style: textTheme.titleMedium,
                                                  ),

                                                  // Categories
                                                  Wrap(
                                                    direction: Axis.horizontal,
                                                    children:
                                                        purchasesInvoiceCategories
                                                            .map((PurchaseCategory
                                                                category,) {
                                                      final bool isSelected =
                                                          category ==
                                                              product;
                                                      return GestureDetector(
                                                        behavior:
                                                            HitTestBehavior.opaque,
                                                        onTap: () => isSelected
                                                            ? context
                                                                .read<
                                                                    NewPurchaseCubit>()
                                                                .setPurchaseCategory(
                                                                    null,)
                                                            : context
                                                                .read<
                                                                    NewPurchaseCubit>()
                                                                .setPurchaseCategory(
                                                                    category,),
                                                        child: Container(
                                                          margin:
                                                              const EdgeInsetsDirectional
                                                                  .only(
                                                            bottom: 12.0,
                                                            end: 8,
                                                          ),
                                                          decoration:
                                                              kContainerDecoration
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
                                                              OutlineRadioButton<
                                                                  PurchaseCategory>(
                                                                value: category,
                                                                groupValue: state
                                                                    .purchaseCategory,
                                                                onChanged: (
                                                                  PurchaseCategory?
                                                                      value,
                                                                ) =>
                                                                    isSelected
                                                                        ? context
                                                                            .read<
                                                                                NewPurchaseCubit>()
                                                                            .setPurchaseCategory(
                                                                              null,
                                                                            )
                                                                        : context
                                                                            .read<
                                                                                NewPurchaseCubit>()
                                                                            .setPurchaseCategory(
                                                                              value,
                                                                            ),
                                                              ),

                                                              Padding(
                                                                padding:
                                                                    const EdgeInsetsDirectional
                                                                        .only(
                                                                        end: 8.0,),
                                                                child: Text(
                                                                  category.name(
                                                                    languageCode,
                                                                  ),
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
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      child: DottedBorder(
                                        borderType: BorderType.RRect,
                                        radius: const Radius.circular(kRadius),
                                        dashPattern: const <double>[8, 10],
                                        color: kWhiteColor300,
                                        child: SizedBox(
                                          width: size.width,
                                          height: 60,
                                          child: Center(
                                            child: Text(
                                              LocaleKeys.add_new_product.tr(),
                                              style: textTheme.titleLarge?.copyWith(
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
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: ElevatedButton(
                                    onPressed: () {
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
                          ),
                        ],
                      ),
                    ),

                    // 2.3. The payments.
                    Padding(
                      padding: pagePadding,
                      child: Stack(
                        children: <Widget>[
                          // Form
                          ListView(
                            children: const <Widget>[
                              // Payment method.
                              // BorderlessTextField(
                              //   labelWidget: Text(
                              //     LocaleKeys.payment_method.tr(),
                              //     style: fieldLabelTextStyle,
                              //   ),
                              // ),
                              //
                              // // Payment amount.
                              // BorderlessTextField(
                              //   labelWidget: Text(
                              //     LocaleKeys.payment_amount.tr(),
                              //     style: fieldLabelTextStyle,
                              //   ),
                              // ),
                              //
                              // // Payment date.
                              // BorderlessTextField(
                              //   labelWidget: Text(
                              //     LocaleKeys.payment_date.tr(),
                              //     style: fieldLabelTextStyle,
                              //   ),
                              // ),
                              //
                              // // Payment note.
                              // BorderlessTextField(
                              //   labelWidget: Text(
                              //     LocaleKeys.payment_note.tr(),
                              //     style: fieldLabelTextStyle,
                              //   ),
                              // ),
                              //
                              // // Add payment button.
                              // Padding(
                              //   padding: const EdgeInsets.symmetric(vertical: 16),
                              //   child: ElevatedButton(
                              //     onPressed: () {},
                              //     child: Text(LocaleKeys.add_payment.tr()),
                              //   ),
                              // ),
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
                                onPressed: () {},
                                isLoading: state.requestStatus.isLoading,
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
