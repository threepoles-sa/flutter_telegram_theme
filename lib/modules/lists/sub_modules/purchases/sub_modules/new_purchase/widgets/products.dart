part of '../new_purchase_view.dart';

class Products extends StatefulWidget {
  final VoidCallback onNext;
  final String currency;

  const Products({required this.currency, required this.onNext, super.key});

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
                        onTap: () => stater(() => selectedCategory = category),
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
                          onEditingComplete: () => quantityNode.requestFocus(),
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
                                    context
                                        .read<NewPurchaseCubit>()
                                        .removeProduct(product);
                                  }
                                },
                                onPress: () {
                                  if (!state.requestStatus.isLoading) {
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
                        onTap: () {
                          if (!state.requestStatus.isLoading) {
                            newProductSheet(context: context);
                          }
                        },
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
          ],
        ),
      ),
    );
  }
}
