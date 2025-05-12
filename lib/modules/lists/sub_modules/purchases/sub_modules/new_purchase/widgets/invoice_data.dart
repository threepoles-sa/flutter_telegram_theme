part of '../new_purchase_view.dart';

class InvoiceData extends StatelessWidget {
  final VoidCallback onNext;

  final GlobalKey<FormState> invoiceFrom;

  // Fields controllers.
  final TextEditingController supplierNameController;
  final TextEditingController supplierPhoneController;
  final TextEditingController invoiceNumberController;

  final FocusNode supplierNameFocusNode;
  final FocusNode supplierPhoneFocusNode;
  final FocusNode invoiceNumberFocusNode;

  // final GlobalKey<AutoCompleteTextFieldState<Supplier?>> autoCompleteFieldKey;
  final List<String> allPurchaseCategories;

  final String timeFormat;
  final String dateFormat;

  const InvoiceData({
    required this.onNext,
    required this.invoiceFrom,
    required this.supplierNameController,
    required this.supplierPhoneController,
    required this.invoiceNumberController,
    required this.supplierNameFocusNode,
    required this.supplierPhoneFocusNode,
    required this.invoiceNumberFocusNode,
    // required this.autoCompleteFieldKey,
    required this.allPurchaseCategories,
    required this.timeFormat,
    required this.dateFormat,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final EdgeInsets pagePadding = const EdgeInsets.symmetric(horizontal: 0.0);
    final EdgeInsets rowPadding =
        const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0);

    final TextTheme textTheme = context.textTheme;
    final TextStyle? fieldLabelTextStyle =
        textTheme.titleSmall?.copyWith(color: kWhiteColor300);
    final bool isRtl = context.isRtl;

    return Padding(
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
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen: (
                          NewPurchaseState previous,
                          NewPurchaseState current,
                        ) =>
                            previous.requestStatus != current.requestStatus ||
                            previous.purchasedTime != current.purchasedTime ||
                            previous.purchasedDate != current.purchasedDate,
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
                                initialValue: state.purchasedDate
                                        ?.formatDate(dateFormat: dateFormat) ??
                                    '',
                                onTap: () async {
                                  if (!state.requestStatus.isLoading) {
                                    final DateTime? pickedDate =
                                        await DateTimeHelper.datePicker(
                                      context: context,
                                      title: LocaleKeys.purchase_date.tr(),
                                      initialDate: state.purchasedDate,
                                      maxDate: DateTime.now(),
                                    );

                                    if (pickedDate != null) {
                                      context
                                          .read<NewPurchaseCubit>()
                                          .setPurchasedDate(
                                            pickedDate,
                                          );
                                    }
                                  }
                                },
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
                                validator: (
                                  String? value,
                                ) =>
                                    value.isBlank
                                        ? LocaleKeys.add_purchase_date.tr()
                                        : null,
                              ),
                            ),
                            kHorizontalSpace,

                            // Purchase time.
                            Expanded(
                              child: BorderlessTextField(
                                enabled: false,
                                initialValue:
                                    state.purchasedTime?.formatDateToTime(
                                          timeFormat: timeFormat,
                                        ) ??
                                        '',
                                onTap: () async {
                                  if (!state.requestStatus.isLoading) {
                                    final DateTime? pickedTime =
                                        await DateTimeHelper.timeDialogPicker(
                                      context: context,
                                      title: LocaleKeys.purchase_time.tr(),
                                      initialTime: state.purchasedTime,
                                    );
                                    if (pickedTime != null) {
                                      context
                                          .read<NewPurchaseCubit>()
                                          .setPurchasedTime(
                                            pickedTime,
                                          );
                                    }
                                  }
                                },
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
                                validator: (
                                  String? value,
                                ) =>
                                    value.isBlank
                                        ? LocaleKeys.add_purchase_time.tr()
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
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen: (
                          NewPurchaseState previous,
                          NewPurchaseState current,
                        ) =>
                            previous.requestStatus != current.requestStatus ||
                            previous.selectedSupplier !=
                                current.selectedSupplier ||
                            previous.suppliers != current.suppliers,
                        builder: (
                          BuildContext context,
                          NewPurchaseState state,
                        ) =>
                            CustomAutoCompleteTextField<Supplier?>(
                          focusNode: supplierNameFocusNode,
                          controller: supplierNameController,
                          enabled: !state.requestStatus.isLoading,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.name,
                          suggestions: state.suppliers,
                          textChanged: (String value) {
                            if (!state.requestStatus.isLoading &&
                                context.mounted) {
                              context
                                  .read<NewPurchaseCubit>()
                                  .setSupplierName(value);
                            }
                          },
                          itemSubmitted: (Supplier? value) {
                            supplierNameController.text = value?.name ?? '';
                            supplierPhoneController.text =
                                value?.phoneNumber ?? '';
                            logger.i(
                              'Supplier name: $value',
                            );
                            context.read<NewPurchaseCubit>().setSupplier(value);
                            // supplierPhoneFocusNode.requestFocus();
                            return value;
                          },
                          itemFilter: (Supplier? suggestion, String input) {
                            final String namePattern =
                                (suggestion?.name ?? '').toLowerCase();
                            final String phoneNumberPattern =
                                (suggestion?.phoneNumber ?? '').toLowerCase();
                            input = input.toLowerCase();
                            return namePattern.contains(input) ||
                                phoneNumberPattern.contains(input);
                          },
                          itemBuilder: (
                            BuildContext context,
                            Supplier? suggestion,
                          ) =>
                              Directionality(
                            textDirection: TextDirection.ltr,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 18,
                              ),
                              child: RichText(
                                textDirection: TextDirection.ltr,
                                textAlign: TextAlign.left,
                                text: TextSpan(
                                  style: textTheme.bodyLarge,
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: suggestion?.fullPhoneNumber
                                              .formatPhoneNumber ??
                                          '',
                                    ),
                                    TextSpan(
                                      text:
                                          (suggestion?.phoneNumber.isNotBlank ??
                                                  false)
                                              ? ' | '
                                              : '',
                                    ),
                                    TextSpan(
                                      text: suggestion?.name ?? '',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          itemSorter: (
                            Supplier? a,
                            Supplier? b,
                          ) =>
                              a?.name == b?.name
                                  ? 0
                                  : (a?.name.length ?? 0) >
                                          (b?.name.length ?? 0)
                                      ? -1
                                      : 1,
                          labelWidget: RichText(
                            text: TextSpan(
                              text: LocaleKeys.supplier_name.tr(),
                              style: fieldLabelTextStyle,
                              children: const <InlineSpan>[
                                kMandatoryField,
                              ],
                            ),
                          ),
                          suffixWidget: (state.selectedSupplier?.name).isBlank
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
                          validator: (String? value) => value.isBlank
                              ? LocaleKeys.add_supplier_name.tr()
                              : null,
                        ),
                      ),
                    ),

                    // Supplier phone number.
                    Padding(
                      padding: rowPadding,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                          buildWhen: (
                            NewPurchaseState previous,
                            NewPurchaseState current,
                          ) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.selectedCountry !=
                                  current.selectedCountry ||
                              previous.selectedSupplier?.phoneNumber !=
                                  current.selectedSupplier?.phoneNumber ||
                              previous.suppliers != current.suppliers,
                          builder: (
                            BuildContext context,
                            NewPurchaseState state,
                          ) {
                            final intl_countries.Country?
                                selectedCountrySettings =
                                state.selectedCountry.intlCountry;
                            return CustomAutoCompleteTextField<Supplier?>(
                              // autoCompleteFieldKey: autoCompleteFieldKey,
                              enabled: !state.requestStatus.isLoading,
                              maxLength:
                                  selectedCountrySettings?.maxLength ?? 0,
                              errorText:
                                  LocaleKeys.add_supplier_phone_number.tr(),
                              controller: supplierPhoneController,
                              errorTextDirection:
                                  isRtl ? TextDirection.rtl : null,
                              suggestions: state.suppliers,
                              textChanged: (String value) =>
                                  !state.requestStatus.isLoading &&
                                          context.mounted
                                      ? context
                                          .read<NewPurchaseCubit>()
                                          .setSupplierPhoneNumber(value)
                                      : null,
                              focusNode: supplierPhoneFocusNode,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.phone,
                              inputFormatters: kPhoneNumberFormatter,
                              validator: (String? value) =>
                                  FormValidator.phoneNumber(
                                length: selectedCountrySettings?.maxLength ?? 0,
                                value: supplierPhoneController.text,
                                message: LocaleKeys
                                    .you_must_enter_the_phone_number_correctly
                                    .tr(),
                              ),
                              itemSorter: (
                                Supplier? a,
                                Supplier? b,
                              ) =>
                                  a?.name == b?.name
                                      ? 0
                                      : (a?.name.length ?? 0) >
                                              (b?.name.length ?? 0)
                                          ? -1
                                          : 1,
                              itemSubmitted: (
                                Supplier? value,
                              ) {
                                supplierPhoneController.text =
                                    value?.phoneNumber ?? '';
                                supplierNameController.text = value?.name ?? '';

                                final Country? extractedCountry =
                                    CountryParser.tryParsePhoneCode(
                                  value?.dialCode ?? '',
                                );

                                if (extractedCountry != null) {
                                  context
                                      .read<NewPurchaseCubit>()
                                      .setSupplierDialCode(
                                        extractedCountry,
                                      );
                                }

                                context
                                    .read<NewPurchaseCubit>()
                                    .setSupplier(value);

                                invoiceNumberFocusNode.requestFocus();

                                return value;
                              },
                              itemFilter: (
                                Supplier? suggestion,
                                String input,
                              ) {
                                final String namePattern =
                                    (suggestion?.name ?? '').toLowerCase();
                                final String phoneNumberPattern =
                                    (suggestion?.phoneNumber ?? '')
                                        .toLowerCase();
                                input = input.toLowerCase();

                                logger.i(
                                  'Supplier suggestion: $suggestion',
                                );

                                return namePattern.contains(input) ||
                                    phoneNumberPattern.contains(input);
                              },
                              itemBuilder: (
                                BuildContext context,
                                Supplier? suggestion,
                              ) =>
                                  Directionality(
                                textDirection: TextDirection.ltr,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 18,
                                  ),
                                  child: RichText(
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.left,
                                    text: TextSpan(
                                      style: textTheme.bodyLarge,
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: suggestion?.fullPhoneNumber
                                                  .formatPhoneNumber ??
                                              '',
                                        ),
                                        TextSpan(
                                          text: (suggestion?.phoneNumber
                                                      .isNotBlank ??
                                                  false)
                                              ? ' | '
                                              : '',
                                        ),
                                        TextSpan(
                                          text: suggestion?.name ?? '',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              labelWidget: RichText(
                                text: TextSpan(
                                  text: LocaleKeys.supplier_phone_number.tr(),
                                  style: fieldLabelTextStyle,
                                  children: const <InlineSpan>[
                                    kMandatoryField,
                                  ],
                                ),
                              ),
                              prefixWidget: Padding(
                                padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                                child: IntrinsicHeight(
                                  child: Row(
                                    spacing: 6,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      // Dial code
                                      BlocBuilder<NewPurchaseCubit,
                                          NewPurchaseState>(
                                        buildWhen: (
                                          NewPurchaseState previous,
                                          NewPurchaseState current,
                                        ) =>
                                            previous.selectedCountry !=
                                            current.selectedCountry,
                                        builder: (
                                          BuildContext context,
                                          NewPurchaseState state,
                                        ) =>
                                            DialPicker(
                                          selectedCountry:
                                              state.selectedCountry,
                                          onSelectCountry: (Country country) =>
                                              context
                                                  .read<NewPurchaseCubit>()
                                                  .setSupplierDialCode(
                                                    country,
                                                  ),
                                        ),
                                      ),

                                      // Divider
                                      const VerticalDivider(
                                        width: 3,
                                        endIndent: 2,
                                        indent: 2,
                                        color: kBlackColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              suffixWidget:
                                  (state.selectedSupplier?.phoneNumber).isBlank
                                      ? null
                                      : IconButton(
                                          onPressed: () {
                                            context
                                                .read<NewPurchaseCubit>()
                                                .setSupplierPhoneNumber('');
                                            supplierPhoneController.clear();
                                          },
                                          icon: const Icon(
                                            Icons.close,
                                            color: kDarkWhiteColor400,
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
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen: (
                          NewPurchaseState previous,
                          NewPurchaseState current,
                        ) =>
                            previous.requestStatus != current.requestStatus ||
                            previous.invoiceNumber != current.invoiceNumber,
                        builder: (
                          BuildContext context,
                          NewPurchaseState state,
                        ) =>
                            BorderlessTextField(
                          controller: invoiceNumberController,
                          focusNode: invoiceNumberFocusNode,
                          enabled: !state.requestStatus.isLoading,
                          labelWidget: RichText(
                            text: TextSpan(
                              text: LocaleKeys.invoice_number_from_the_supplier
                                  .tr(),
                              style: fieldLabelTextStyle,
                            ),
                          ),
                          onChanged: (String? value) =>
                              context.read<NewPurchaseCubit>().setInvoiceNumber(
                                    value,
                                  ),
                          suffixWidget: state.invoiceNumber.isBlank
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
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen: (
                          NewPurchaseState previous,
                          NewPurchaseState current,
                        ) =>
                            previous.requestStatus != current.requestStatus ||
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
                            final bool isSelected =
                                category == state.purchaseCategory;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (!state.requestStatus.isLoading) {
                                  context
                                      .read<NewPurchaseCubit>()
                                      .setPurchaseCategory(
                                        category,
                                      );
                                }
                              },
                              child: Container(
                                margin: const EdgeInsetsDirectional.only(
                                  bottom: 12.0,
                                  end: 8,
                                ),
                                decoration: kContainerDecoration.copyWith(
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
                                    OutlineRadioButton<String>(
                                      value: category,
                                      groupValue: state.purchaseCategory,
                                      onChanged: (
                                        String? value,
                                      ) =>
                                          context
                                              .read<NewPurchaseCubit>()
                                              .setPurchaseCategory(
                                                value,
                                              ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        end: 8.0,
                                      ),
                                      child: Text(
                                        category.tr(),
                                        style: textTheme.titleMedium?.copyWith(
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

          // Next button
          Padding(
            padding: rowPadding,
            child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
              builder: (BuildContext context, NewPurchaseState state) =>
                  ElevatedButton(
                onPressed: () {
                  if (state.purchaseCategory.isBlank) {
                    CustomSnackBar.warning(
                      context,
                      message: LocaleKeys.select_purchase_category.tr(),
                    );
                    return;
                  }

                  if (invoiceFrom.currentState?.validate() ?? false) {
                    onNext();
                  }
                },
                child: Text(LocaleKeys.adding_products.tr()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
