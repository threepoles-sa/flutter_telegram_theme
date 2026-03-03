part of '../new_purchase_view.dart';

class InvoiceData extends StatefulWidget {
  final User currentUser;
  final bool isUserSpecialist;
  final bool createPurchaseForSelfOnly;
  final VoidCallback onNext;
  final GlobalKey<FormState> invoiceFrom;
  final String? initialSupplierName;
  final String? initialSupplierPhone;
  final String? initialInvoiceNumber;
  final FocusNode supplierNameFocusNode;
  final FocusNode supplierPhoneFocusNode;
  final FocusNode invoiceNumberFocusNode;
  final List<String> allPurchaseCategories;
  final String timeFormat;
  final String dateFormat;

  const InvoiceData({
    required this.currentUser,
    required this.isUserSpecialist,
    required this.createPurchaseForSelfOnly,
    required this.onNext,
    required this.invoiceFrom,
    required this.supplierNameFocusNode,
    required this.supplierPhoneFocusNode,
    required this.invoiceNumberFocusNode,
    required this.allPurchaseCategories,
    required this.timeFormat,
    required this.dateFormat,
    this.initialSupplierName,
    this.initialSupplierPhone,
    this.initialInvoiceNumber,
    super.key,
  });

  @override
  State<InvoiceData> createState() => _InvoiceDataState();
}

class _InvoiceDataState extends State<InvoiceData>
    with AutomaticKeepAliveClientMixin {
  late final TextEditingController supplierNameController;
  late final TextEditingController supplierPhoneController;
  late final TextEditingController invoiceNumberController;

  /// Flag to prevent textChanged from overriding supplier when selecting from suggestions
  bool _isSelectingSupplier = false;

  @override
  void initState() {
    super.initState();
    supplierNameController = TextEditingController(
      text: widget.initialSupplierName ?? '',
    );
    supplierPhoneController = TextEditingController(
      text: widget.initialSupplierPhone ?? '',
    );
    invoiceNumberController = TextEditingController(
      text: widget.initialInvoiceNumber ?? '',
    );

    if (widget.isUserSpecialist) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final NewPurchaseCubit cubit = context.read<NewPurchaseCubit>();
        if (cubit.state.selectedBeneficiary == null) {
          cubit.setSelectedBeneficiary(widget.currentUser);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant InvoiceData oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Sync controllers when the incoming initial values change. This keeps
    // the text fields in sync with cubit state (e.g., when duplicating and
    // the user edits supplier data which updates the cubit).
    if (oldWidget.initialSupplierName != widget.initialSupplierName) {
      supplierNameController.text = widget.initialSupplierName ?? '';
    }

    if (oldWidget.initialSupplierPhone != widget.initialSupplierPhone) {
      supplierPhoneController.text = widget.initialSupplierPhone ?? '';
    }

    if (oldWidget.initialInvoiceNumber != widget.initialInvoiceNumber) {
      invoiceNumberController.text = widget.initialInvoiceNumber ?? '';
    }
  }

  @override
  void dispose() {
    supplierNameController.dispose();
    supplierPhoneController.dispose();
    invoiceNumberController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> importFromContacts(BuildContext context, int phoneLength) async {
    try {
      await AppPermissionHelper.requestPermission(
        appPermission: AppPermission.contacts,
        onDenied: () => CustomSnackBar.warning(
          context,
          clearOldSnack: true,
          message: LocaleKeys.contacts_permission_required.tr(),
        ),
        onPermanentlyDenied: () => CustomSnackBar.warning(
          context,
          clearOldSnack: true,
          message: LocaleKeys.contacts_permission_permanently_denied.tr(),
          duration: const Duration(seconds: 30),
          actionText: LocaleKeys.open_settings.tr(),
          onPressed: () => openAppSettings(),
        ),
        onGranted: () async {
          final String? contactId = await FlutterContacts.native.showPicker();

          if (contactId != null) {
            final Contact? contact = await FlutterContacts.get(
              contactId,
              properties: ContactProperties.all,
            );

            if (contact == null) {
              return;
            }
            if (contact.displayName.isNotBlank) {
              supplierNameController.text = contact.displayName ?? '';
              if (context.mounted) {
                context.read<NewPurchaseCubit>().setSupplierName(
                  contact.displayName,
                );
              }
            }

            if (contact.phones.isNotEmpty) {
              final String fullPhoneNumber = contact.phones.first.number
                  .replaceAll(RegExp(r'[^\d+]'), '')
                  .replaceAll('+', '');

              String phone = fullPhoneNumber.toString();
              // Truncate or extract last N digits if needed
              if (phoneLength > 0 && phone.length > phoneLength) {
                phone = phone.substring(phone.length - phoneLength);
              }

              final intl_countries.Country? selectedCountry = intl_countries
                  .countries
                  .cast<intl_countries.Country?>()
                  .firstWhere(
                    (intl_countries.Country? country) =>
                        country != null &&
                        fullPhoneNumber.startsWith(country.dialCode),
                    orElse: () => null,
                  );

              if (selectedCountry != null) {
                final Country? parsedCountry = CountryParser.tryParsePhoneCode(
                  selectedCountry.dialCode,
                );

                // Extract the phone length from the selected country
                final int phoneLength =
                    parsedCountry?.intlCountry?.maxLength ?? 0;
                phone = fullPhoneNumber.toString();
                if (phoneLength > 0 && phone.length > phoneLength) {
                  phone = phone.substring(phone.length - phoneLength);
                }

                if (parsedCountry != null && context.mounted) {
                  context.read<NewPurchaseCubit>().setSupplierDialCode(
                    parsedCountry,
                  );
                }
              }

              supplierPhoneController.text = phone;
              if (context.mounted) {
                context.read<NewPurchaseCubit>().setSupplierPhoneNumber(phone);
              }
            }
          }
        },
      );
    } catch (e, s) {
      logger.e('Failed to import contact', error: e, stackTrace: s);
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.failed_to_import_contacts.tr(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final EdgeInsets pagePadding = const EdgeInsets.symmetric(horizontal: 0.0);
    final EdgeInsets rowPadding = const EdgeInsets.symmetric(
      vertical: 8.0,
      horizontal: 16.0,
    );

    final TextTheme textTheme = context.textTheme;
    final TextStyle? fieldLabelTextStyle = textTheme.bodyLarge?.copyWith(
      color: context.appColors.onSurfaceSecondary,
    );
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
                key: widget.invoiceFrom,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Date & Time of purchase.
                    Padding(
                      padding: rowPadding,
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen:
                            (
                              NewPurchaseState previous,
                              NewPurchaseState current,
                            ) =>
                                previous.requestStatus !=
                                    current.requestStatus ||
                                previous.purchasedTime !=
                                    current.purchasedTime ||
                                previous.purchasedDate != current.purchasedDate,
                        builder:
                            (
                              BuildContext context,
                              NewPurchaseState state,
                            ) => Row(
                              children: <Widget>[
                                // Purchase date.
                                Expanded(
                                  child: BorderlessTextField(
                                    enabled: false,
                                    initialValue:
                                        state.purchasedDate?.formatDate(
                                          dateFormat: widget.dateFormat,
                                        ) ??
                                        '',
                                    onTap: () async {
                                      if (!state.requestStatus.isLoading) {
                                        final DateTime? pickedDate =
                                            await DateTimeHelper.datePicker(
                                              context: context,
                                              title: LocaleKeys.purchase_date
                                                  .tr(),
                                              initialDate: state.purchasedDate,
                                              maxDate: DateTime.now(),
                                            );

                                        if (pickedDate != null) {
                                          context
                                              .read<NewPurchaseCubit>()
                                              .setPurchasedDate(pickedDate);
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
                                    suffixWidget: Icon(
                                      Icons.calendar_today_rounded,
                                      color:
                                          context.appColors.onSurfaceSecondary,
                                    ),
                                    validator: (String? value) => value.isBlank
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
                                          timeFormat: widget.timeFormat,
                                        ) ??
                                        '',
                                    onTap: () async {
                                      if (!state.requestStatus.isLoading) {
                                        final DateTime? pickedTime =
                                            await DateTimeHelper.timeDialogPicker(
                                              context: context,
                                              title: LocaleKeys.purchase_time
                                                  .tr(),
                                              initialTime: state.purchasedTime,
                                            );
                                        if (pickedTime != null) {
                                          context
                                              .read<NewPurchaseCubit>()
                                              .setPurchasedTime(pickedTime);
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
                                    suffixWidget: Icon(
                                      Icons.access_time_outlined,
                                      color:
                                          context.appColors.onSurfaceSecondary,
                                    ),
                                    validator: (String? value) => value.isBlank
                                        ? LocaleKeys.add_purchase_time.tr()
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ),

                    // Invoice number.
                    Padding(
                      padding: rowPadding,
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen:
                            (
                              NewPurchaseState previous,
                              NewPurchaseState current,
                            ) =>
                                previous.requestStatus !=
                                    current.requestStatus ||
                                previous.invoiceNumber != current.invoiceNumber,
                        builder:
                            (BuildContext context, NewPurchaseState state) =>
                                BorderlessTextField(
                                  controller: invoiceNumberController,
                                  focusNode: widget.invoiceNumberFocusNode,
                                  enabled: !state.requestStatus.isLoading,
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text: LocaleKeys
                                          .invoice_number_from_the_supplier
                                          .tr(),
                                      style: fieldLabelTextStyle,
                                    ),
                                  ),
                                  textInputAction: TextInputAction.next,
                                  onChanged: (String? value) => context
                                      .read<NewPurchaseCubit>()
                                      .setInvoiceNumber(value),
                                  onEditingComplete: () => widget
                                      .supplierNameFocusNode
                                      .requestFocus(),
                                  suffixWidget: state.invoiceNumber.isBlank
                                      ? null
                                      : IconButton(
                                          onPressed: () => context
                                              .read<NewPurchaseCubit>()
                                              .setInvoiceNumber(null),
                                          icon: Icon(
                                            Icons.close,
                                            color: context
                                                .appColors
                                                .onSurfaceSecondary,
                                          ),
                                        ),
                                ),
                      ),
                    ),

                    // Supplier
                    Padding(
                      padding: rowPadding.copyWith(top: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          RichText(
                            text: TextSpan(
                              text: LocaleKeys.the_supplier.tr(),
                              style: textTheme.titleMedium,
                              children: const <InlineSpan>[kMandatoryField],
                            ),
                          ),

                          // Import from contacts button (hidden on web)
                          if (!kIsWeb)
                            BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                              buildWhen:
                                  (
                                    NewPurchaseState previous,
                                    NewPurchaseState current,
                                  ) =>
                                      previous.requestStatus !=
                                          current.requestStatus ||
                                      previous.selectedCountry !=
                                          current.selectedCountry,
                              builder:
                                  (
                                    BuildContext context,
                                    NewPurchaseState state,
                                  ) => InkWell(
                                    onTap: state.requestStatus.isLoading
                                        ? null
                                        : () => importFromContacts(
                                            context,
                                            state
                                                    .selectedCountry
                                                    .intlCountry
                                                    ?.maxLength ??
                                                0,
                                          ),
                                    child: Row(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: <Widget>[
                                        const Icon(
                                          Icons.contact_phone,
                                          size: 18,
                                          color: kDarkGreenColor,
                                        ),
                                        Text(
                                          LocaleKeys.select_from_contacts.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kDarkGreenColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ),
                        ],
                      ),
                    ),

                    // Supplier name.
                    Padding(
                      padding: rowPadding,
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen:
                            (
                              NewPurchaseState previous,
                              NewPurchaseState current,
                            ) =>
                                previous.requestStatus !=
                                    current.requestStatus ||
                                previous.selectedSupplier !=
                                    current.selectedSupplier ||
                                previous.suppliers != current.suppliers,
                        builder:
                            (
                              BuildContext context,
                              NewPurchaseState state,
                            ) => CustomAutoCompleteTextField<Supplier?>(
                              focusNode: widget.supplierNameFocusNode,
                              controller: supplierNameController,
                              enabled: !state.requestStatus.isLoading,
                              textInputAction: TextInputAction.done,
                              keyboardType: TextInputType.name,
                              suggestions: state.suppliers,
                              textChanged: (String value) {},
                              itemSubmitted: (Supplier? value) {
                                _isSelectingSupplier = true;
                                supplierNameController.text = value?.name ?? '';
                                supplierPhoneController.text =
                                    value?.phoneNumber ?? '';
                                context.read<NewPurchaseCubit>().setSupplier(
                                  value,
                                );
                                // Reset flag after a short delay to allow for any pending callbacks
                                Future<void>.delayed(
                                  const Duration(milliseconds: 100),
                                  () => _isSelectingSupplier = false,
                                );
                                // widget.supplierPhoneFocusNode.requestFocus();
                                return value;
                              },
                              itemFilter: (Supplier? suggestion, String input) {
                                final String namePattern =
                                    (suggestion?.name ?? '').toLowerCase();
                                final String phoneNumberPattern =
                                    (suggestion?.phoneNumber ?? '')
                                        .toLowerCase();
                                input = input.toLowerCase();
                                return namePattern.contains(input) ||
                                    phoneNumberPattern.contains(input);
                              },
                              itemBuilder:
                                  (
                                    BuildContext context,
                                    Supplier? suggestion,
                                  ) => Directionality(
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
                                              text:
                                                  suggestion
                                                      ?.fullPhoneNumber
                                                      .formatPhoneNumber ??
                                                  '',
                                            ),
                                            TextSpan(
                                              text:
                                                  (suggestion
                                                          ?.phoneNumber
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
                              itemSorter: (Supplier? a, Supplier? b) =>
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
                                  children: const <InlineSpan>[kMandatoryField],
                                ),
                              ),
                              suffixWidget:
                                  (state.selectedSupplier?.name).isBlank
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
                                        color: kBlackColor900,
                                      ),
                                    ),
                              validator: (String? value) {
                                final String effective =
                                    value ?? supplierNameController.text;
                                return effective.isBlank
                                    ? LocaleKeys.add_supplier_name.tr()
                                    : null;
                              },
                            ),
                      ),
                    ),

                    // Supplier phone number.
                    Padding(
                      padding: rowPadding,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                          buildWhen:
                              (
                                NewPurchaseState previous,
                                NewPurchaseState current,
                              ) =>
                                  previous.requestStatus !=
                                      current.requestStatus ||
                                  previous.selectedCountry !=
                                      current.selectedCountry ||
                                  previous.selectedSupplier?.phoneNumber !=
                                      current.selectedSupplier?.phoneNumber ||
                                  previous.suppliers != current.suppliers,
                          builder: (BuildContext context, NewPurchaseState state) {
                            final intl_countries.Country?
                            selectedCountrySettings =
                                state.selectedCountry.intlCountry;
                            return CustomAutoCompleteTextField<Supplier?>(
                              // autoCompleteFieldKey: autoCompleteFieldKey,
                              enabled: !state.requestStatus.isLoading,
                              maxLength:
                                  selectedCountrySettings?.maxLength ?? 0,
                              errorText: LocaleKeys.add_supplier_phone_number
                                  .tr(),
                              controller: supplierPhoneController,
                              errorTextDirection: isRtl
                                  ? TextDirection.rtl
                                  : null,
                              suggestions: state.suppliers,
                              textChanged: (String value) {
                                // Do not update cubit on every keystroke. We'll
                                // sync the controller value to the cubit when
                                // the user taps the Next button.
                                if (_isSelectingSupplier) return;
                                logger.i(
                                  'Supplier phone edited (local): $value',
                                );
                              },
                              focusNode: widget.supplierPhoneFocusNode,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.phone,
                              inputFormatters: <TextInputFormatter>[
                                ...kPhoneNumberFormatter,
                                PhonePasteFormatter(
                                  dialCode: state.selectedCountry.phoneCode,
                                ),
                              ],
                              validator: (String? value) =>
                                  FormValidator.phoneNumber(
                                    length:
                                        selectedCountrySettings?.maxLength ?? 0,
                                    value: supplierPhoneController.text,
                                    message: LocaleKeys
                                        .you_must_enter_the_phone_number_correctly
                                        .tr(),
                                  ),
                              itemSorter: (Supplier? a, Supplier? b) =>
                                  a?.name == b?.name
                                  ? 0
                                  : (a?.name.length ?? 0) >
                                        (b?.name.length ?? 0)
                                  ? -1
                                  : 1,
                              itemSubmitted: (Supplier? value) {
                                _isSelectingSupplier = true;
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
                                      .setSupplierDialCode(extractedCountry);
                                }

                                context.read<NewPurchaseCubit>().setSupplier(
                                  value,
                                );

                                // Reset flag after a short delay to allow for any pending callbacks
                                Future<void>.delayed(
                                  const Duration(milliseconds: 100),
                                  () => _isSelectingSupplier = false,
                                );

                                widget.invoiceNumberFocusNode.requestFocus();

                                return value;
                              },
                              itemFilter: (Supplier? suggestion, String input) {
                                final String namePattern =
                                    (suggestion?.name ?? '').toLowerCase();
                                final String phoneNumberPattern =
                                    (suggestion?.phoneNumber ?? '')
                                        .toLowerCase();
                                input = input.toLowerCase();

                                return namePattern.contains(input) ||
                                    phoneNumberPattern.contains(input);
                              },
                              itemBuilder:
                                  (
                                    BuildContext context,
                                    Supplier? suggestion,
                                  ) => Directionality(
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
                                              text:
                                                  suggestion
                                                      ?.fullPhoneNumber
                                                      .formatPhoneNumber ??
                                                  '',
                                            ),
                                            TextSpan(
                                              text:
                                                  (suggestion
                                                          ?.phoneNumber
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
                                  children: const <InlineSpan>[kMandatoryField],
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
                                      BlocBuilder<
                                        NewPurchaseCubit,
                                        NewPurchaseState
                                      >(
                                        buildWhen:
                                            (
                                              NewPurchaseState previous,
                                              NewPurchaseState current,
                                            ) =>
                                                previous.selectedCountry !=
                                                current.selectedCountry,
                                        builder:
                                            (
                                              BuildContext context,
                                              NewPurchaseState state,
                                            ) => DialPicker(
                                              favoriteCountries:
                                                  CountryPreferencesService
                                                      .instance
                                                      .favoriteCountries,
                                              listenable:
                                                  CountryPreferencesService
                                                      .instance,
                                              selectedCountry:
                                                  state.selectedCountry,
                                              onSelectCountry:
                                                  (Country country) {
                                                    context
                                                        .read<
                                                          NewPurchaseCubit
                                                        >()
                                                        .setSupplierDialCode(
                                                          country,
                                                        );
                                                    CountryPreferencesService
                                                        .instance
                                                        .moveToTop(
                                                          country.countryCode,
                                                        );
                                                  },
                                            ),
                                      ),

                                      // Divider
                                      VerticalDivider(
                                        width: 3,
                                        endIndent: 2,
                                        indent: 2,
                                        color: context
                                            .appColors
                                            .onSurfaceSecondary,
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
                                        color: kBlackColor900,
                                      ),
                                    ),
                            );
                          },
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
                          children: const <InlineSpan>[kMandatoryField],
                        ),
                      ),
                    ),

                    // Categories
                    Padding(
                      padding: rowPadding,
                      child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                        buildWhen:
                            (
                              NewPurchaseState previous,
                              NewPurchaseState current,
                            ) =>
                                previous.requestStatus !=
                                    current.requestStatus ||
                                previous.purchaseCategory !=
                                    current.purchaseCategory,
                        builder:
                            (
                              BuildContext context,
                              NewPurchaseState state,
                            ) => Wrap(
                              direction: Axis.horizontal,
                              children: widget.allPurchaseCategories.map((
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
                                          .setPurchaseCategory(category);
                                    }
                                  },
                                  child: Container(
                                    margin: const EdgeInsetsDirectional.only(
                                      bottom: 12.0,
                                      end: 8,
                                    ),
                                    decoration: kContainerDecoration.copyWith(
                                      color: isSelected
                                          ? context.appColors.infoCardHeader
                                          : context.appColors.surface,
                                      border: Border.all(
                                        color: isSelected
                                            ? context.appColors.primary
                                            : context.appColors.outline,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        // CheckBox widget
                                        OutlineRadioButton<String>(
                                          value: category,
                                          groupValue: state.purchaseCategory,
                                          onChanged: (String? value) => context
                                              .read<NewPurchaseCubit>()
                                              .setPurchaseCategory(value),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                                end: 8.0,
                                              ),
                                          child: Text(
                                            category.tr(),
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                  color: context
                                                      .appColors
                                                      .onSurfaceHint,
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

                    widget.isUserSpecialist
                        ? Padding(
                            padding: rowPadding.copyWith(top: 16),
                            child:
                                BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                                  buildWhen:
                                      (
                                        NewPurchaseState previous,
                                        NewPurchaseState current,
                                      ) =>
                                          previous.selectedBeneficiary !=
                                              current.selectedBeneficiary ||
                                          previous.requestStatus !=
                                              current.requestStatus,
                                  builder:
                                      (
                                        BuildContext context,
                                        NewPurchaseState state,
                                      ) {
                                        final User beneficiary =
                                            state.selectedBeneficiary ??
                                            widget.currentUser;

                                        return InfoCard(
                                          titleBackgroundColor:
                                              context.appColors.infoCardHeader,
                                          backgroundColor:
                                              context.appColors.surface,
                                          title: RichText(
                                            text: TextSpan(
                                              text: LocaleKeys
                                                  .beneficiary_of_purchases
                                                  .tr(),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    color: context
                                                        .appColors
                                                        .onSurface,
                                                  ),
                                              children: <InlineSpan>[
                                                TextSpan(
                                                  text: ' *',
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                        color: context
                                                            .appColors
                                                            .error,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          bodyPadding: const EdgeInsets.all(12),
                                          body: ResponsiveGridList(
                                            listViewBuilderOptions:
                                                kStaticListViewOptionsRGL,
                                            minItemWidth: 120,
                                            horizontalGridMargin: 0,
                                            verticalGridMargin: 0,
                                            verticalGridSpacing: 12,
                                            horizontalGridSpacing: 12,
                                            maxItemsPerRow: 2,
                                            children: <Widget>[
                                              SmallSpecialistCard(
                                                isSalon: widget
                                                    .createPurchaseForSelfOnly,
                                                key: ValueKey<String?>(
                                                  beneficiary.id,
                                                ),
                                                specialist: beneficiary,
                                                isSelected: true,
                                                onTap: null,
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                ),
                          )
                        : Padding(
                            padding: rowPadding.copyWith(top: 16),
                            child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                              buildWhen:
                                  (
                                    NewPurchaseState previous,
                                    NewPurchaseState current,
                                  ) =>
                                      previous.moduleStatus !=
                                          current.moduleStatus ||
                                      previous.selectedBeneficiary !=
                                          current.selectedBeneficiary ||
                                      previous.users != current.users ||
                                      previous.requestStatus !=
                                          current.requestStatus,
                              builder: (BuildContext context, NewPurchaseState state) {
                                final bool shouldShimmer =
                                    state.moduleStatus.isLoading &&
                                    (state.users == null ||
                                        state.users!.isEmpty);

                                final List<User> displayUsers = shouldShimmer
                                    ? List<User>.generate(
                                        4,
                                        (_) => DummyData.users.first,
                                      )
                                    : (state.users ?? const <User>[]);

                                return Skeletonizer(
                                  enabled: shouldShimmer,
                                  child: InfoCard(
                                    title: Skeleton.keep(
                                      child: RichText(
                                        text: TextSpan(
                                          text: LocaleKeys
                                              .beneficiary_of_purchases
                                              .tr(),
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                color:
                                                    context.appColors.onSurface,
                                              ),
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: ' *',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    color:
                                                        context.appColors.error,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    bodyPadding: const EdgeInsets.all(12),
                                    backgroundColor: context.appColors.surface,
                                    titleBackgroundColor:
                                        context.appColors.infoCardHeader,
                                    body: displayUsers.isEmpty
                                        ? Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Text(
                                              LocaleKeys
                                                  .you_dont_have_specialists_in_your_salon
                                                  .tr(),
                                              textAlign: TextAlign.center,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    color: context
                                                        .appColors
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          )
                                        : ResponsiveGridList(
                                            listViewBuilderOptions:
                                                kStaticListViewOptionsRGL,
                                            minItemWidth: 120,
                                            horizontalGridMargin: 0,
                                            verticalGridMargin: 0,
                                            verticalGridSpacing: 12,
                                            horizontalGridSpacing: 12,
                                            maxItemsPerRow: 2,
                                            children: displayUsers
                                                .map(
                                                  (
                                                    User user,
                                                  ) => SmallSpecialistCard(
                                                    isSalon: widget
                                                        .createPurchaseForSelfOnly,
                                                    key: ValueKey<String?>(
                                                      user.id,
                                                    ),
                                                    specialist: user,
                                                    isSelected:
                                                        user.id ==
                                                        state
                                                            .selectedBeneficiary
                                                            ?.id,
                                                    onTap:
                                                        state
                                                            .requestStatus
                                                            .isLoading
                                                        ? null
                                                        : () => context
                                                              .read<
                                                                NewPurchaseCubit
                                                              >()
                                                              .setSelectedBeneficiary(
                                                                user,
                                                              ),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),

          // Next button
          Padding(
            padding: rowPadding,
            child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
              builder: (BuildContext context, NewPurchaseState state) => SafeArea(
                top: false,
                child: ElevatedButton(
                  onPressed: () {
                    if (state.purchaseCategory.isBlank) {
                      CustomSnackBar.warning(
                        context,
                        message: LocaleKeys.select_purchase_category.tr(),
                      );
                      return;
                    }

                    if (state.selectedBeneficiary == null) {
                      CustomSnackBar.warning(
                        context,
                        message: LocaleKeys.select_beneficiary.tr(),
                      );
                      return;
                    }

                    if (widget.invoiceFrom.currentState?.validate() ?? false) {
                      // Sync supplier fields into cubit state before advancing
                      final String supplierName = supplierNameController.text
                          .trim();
                      final String supplierPhone = supplierPhoneController.text
                          .trim();

                      final NewPurchaseCubit cubit = context
                          .read<NewPurchaseCubit>();
                      cubit.setSupplierName(
                        supplierName.isEmpty ? null : supplierName,
                      );
                      cubit.setSupplierPhoneNumber(
                        supplierPhone.isEmpty ? null : supplierPhone,
                      );

                      widget.onNext();
                    }
                  },
                  child: Text(LocaleKeys.add_products.tr()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
