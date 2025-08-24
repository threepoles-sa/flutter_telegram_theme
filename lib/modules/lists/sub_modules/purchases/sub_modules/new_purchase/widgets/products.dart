part of '../new_purchase_view.dart';

class Products extends StatefulWidget {
  final VoidCallback onNext;
  final String currency;
  final EventSender? eventSender;
  final ShareekEventTags eventTags;

  const Products(
      {required this.currency,
      required this.onNext,
      required this.eventSender,
      required this.eventTags,
      super.key});

  @override
  State<Products> createState() => _ProductsState();
}

class _ProductsState extends State<Products> {
  final EdgeInsets pagePadding = const EdgeInsets.symmetric(horizontal: 0.0);
  final EdgeInsets rowPadding =
      const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0);

  late final TextEditingController nameController = TextEditingController();
  late final TextEditingController priceController = TextEditingController();
  late final TextEditingController quantityController = TextEditingController();
  late final FocusNode nameNode = FocusNode();
  late final FocusNode priceNode = FocusNode();
  late final FocusNode quantityNode = FocusNode();

  late final TextStyle? fieldLabelTextStyle =
      context.textTheme.bodyLarge?.copyWith(color: kBlackColor900);

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    nameNode.dispose();
    priceNode.dispose();
    quantityNode.dispose();
    super.dispose();
  }

  void newProductSheet({
    required BuildContext context,
    int? index,
    Product? product,
    String? initProductName,
    double? productPrice,
    int? productQuantity,
  }) {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextTheme textTheme = context.textTheme;
    double? price = productPrice;
    int? quantity = productQuantity;
    String? productName = initProductName;
    String? selectedCategory = product?.category;
    Product? selectedProduct = product;

    nameController.text = initProductName ?? '';
    priceController.text = productPrice?.toString() ?? '';
    quantityController.text = productQuantity?.toString() ?? '';

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.add_products.tr(),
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
        // Event: add or edit product
        widget.eventSender?.addEvent(
          AnalyticsEvent(
            widget.eventTags.itemClicked,
            properties: <String, dynamic>{
              'item_name': product == null ? 'add_product' : 'edit_product',
              'product_name': productName,
              'category': selectedCategory,
              'price': price,
              'quantity': quantity,
            },
          ),
        );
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
                        onTap: () {
                          stater(() => selectedCategory = category);
                          widget.eventSender?.addEvent(
                            AnalyticsEvent(
                              widget.eventTags.itemClicked,
                              properties: <String, dynamic>{
                                'item_name': 'select_product_category',
                                'category': category,
                              },
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsetsDirectional.only(
                            bottom: 12.0,
                            end: 8,
                          ),
                          decoration: kContainerDecoration.copyWith(
                            color: isSelected ? kPrimaryColor100 : kWhiteColor,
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
                        style: fieldLabelTextStyle,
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
                          onEditingComplete: () => quantityNode.requestFocus(),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          labelWidget: RichText(
                            text: TextSpan(
                              text: LocaleKeys.price.tr(),
                              style: fieldLabelTextStyle,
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
                              ? LocaleKeys.enter_product_price.tr()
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
                              style: fieldLabelTextStyle,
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
                              ? LocaleKeys.enter_product_quantity.tr()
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

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;

    return Padding(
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          LocaleKeys.there_are_no_products_currently.tr(),
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        LocaleKeys.no_products_have_been_added.tr(),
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
                                currency: widget.currency,
                                onRemove: () {
                                  if (!state.requestStatus.isLoading) {
                                    widget.eventSender?.addEvent(
                                      AnalyticsEvent(
                                        widget.eventTags.itemClicked,
                                        properties: <String, dynamic>{
                                          'item_name': 'remove_product',
                                          'product_name': product.name,
                                        },
                                      ),
                                    );
                                    context
                                        .read<NewPurchaseCubit>()
                                        .removeProduct(product);
                                  }
                                },
                                onPress: () {
                                  if (!state.requestStatus.isLoading) {
                                    widget.eventSender?.addEvent(
                                      AnalyticsEvent(
                                        widget.eventTags.itemClicked,
                                        properties: <String, dynamic>{
                                          'item_name': 'edit_product',
                                          'product_name': product.name,
                                        },
                                      ),
                                    );
                                    newProductSheet(
                                      context: context,
                                      index: state.products.indexOf(product),
                                      product: product,
                                      initProductName: product.name,
                                      productPrice: product.cost,
                                      productQuantity: product.quantity,
                                    );
                                  }
                                },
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
                    child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                      builder: (
                        BuildContext context,
                        NewPurchaseState state,
                      ) =>
                          GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (!state.requestStatus.isLoading) {
                            widget.eventSender?.addEvent(
                              AnalyticsEvent(
                                widget.eventTags.itemClicked,
                                properties: <String, dynamic>{
                                  'item_name': 'add_product_button',
                                },
                              ),
                            );
                            newProductSheet(context: context);
                          }
                        },
                        child: DottedBorder(
                          options: const RectDottedBorderOptions(
                            strokeWidth: 1,
                            color: kPrimaryColor,
                            dashPattern: <double>[
                              8,
                              10,
                            ],
                          ),
                          child: SizedBox(
                            width: size.width,
                            height: 60,
                            child: Center(
                              child: Text(
                                LocaleKeys.add_new_product.tr(),
                                style: textTheme.titleLarge?.copyWith(
                                  color: kPrimaryColor,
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
              child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                builder: (
                  BuildContext context,
                  NewPurchaseState state,
                ) =>
                    Padding(
                  padding: const EdgeInsets.only(
                    bottom: 16,
                  ),
                  child: SafeArea(
                    top: false,
                    child: ElevatedButton(
                      onPressed: () {
                        // Validate the form.
                        if (state.products.isEmpty) {
                          CustomSnackBar.warning(
                            context,
                            message: LocaleKeys.please_add_products_to_the_invoice
                                .tr(),
                          );
                          return;
                        }
                    
                        widget.onNext();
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
    );
  }
}
