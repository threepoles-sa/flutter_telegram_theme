part of '../new_reservation_view.dart';

class ClientForm extends StatefulWidget {
  const ClientForm({
    required this.clientFormKey,
    required this.clientNameController,
    required this.clientPhoneController,
    required this.clientPhoneFocusNode,
    super.key,
  });

  final GlobalKey<FormState> clientFormKey;
  final TextEditingController clientNameController;
  final TextEditingController clientPhoneController;
  final FocusNode clientPhoneFocusNode;

  @override
  State<ClientForm> createState() => _ClientFormState();
}

class _ClientFormState extends State<ClientForm> {
  late NewReservationCubit _newReservationCubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _newReservationCubit = context.read<NewReservationCubit>();
  }

  @override
  void dispose() {
    // Do NOT clear client data here. The form widget can be recycled out of
    // view by ScrollablePositionedList while the user is still editing, so
    // wiping state.client on dispose would silently detach any existing
    // customer from the reservation on save.
    // Clearing is handled intentionally by cubit.resetForm() for cashier mode.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    late final TextStyle? fieldLabelTextStyle = context.textTheme.bodyLarge
        ?.copyWith(color: kBlackColor900);

    return Form(
      key: widget.clientFormKey,
      child: BlocBuilder<NewReservationCubit, NewReservationState>(
        buildWhen:
            (NewReservationState previous, NewReservationState current) =>
                previous.requestStatus != current.requestStatus ||
                previous.selectedCountry != current.selectedCountry ||
                previous.clients != current.clients ||
                previous.client != current.client ||
                previous.isSearchingClients != current.isSearchingClients,
        builder: (BuildContext context, NewReservationState state) {
          final intl_countries.Country? selectedCountrySettings =
              state.selectedCountry.intlCountry;
          final bool isLoading = state.requestStatus.isLoading;

          logger.i('All clients: ${state.clients.length}');

          return Column(
            spacing: 16,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Client name with autocomplete
              CustomAutoCompleteTextField<Client?>(
                enabled: !isLoading,
                suggestions: state.clients,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                controller: widget.clientNameController,
                textChanged: (String value) =>
                    _newReservationCubit.searchClientsByName(value),
                onEditingComplete: () => FocusScope.of(
                  context,
                ).requestFocus(widget.clientPhoneFocusNode),
                itemSorter: (Client? a, Client? b) => a?.name == b?.name
                    ? 0
                    : (a?.name?.length ?? 0) > (b?.name?.length ?? 0)
                    ? -1
                    : 1,
                itemSubmitted: (Client? value) {
                  widget.clientNameController.text = value?.name ?? '';
                  widget.clientPhoneController.text = value?.phoneNumber ?? '';

                  final Country? extractedCountry =
                      CountryParser.tryParsePhoneCode(value?.dialCode ?? '');

                  if (extractedCountry != null) {
                    _newReservationCubit.setClientDialCode(extractedCountry);
                  }

                  _newReservationCubit.setClient(value);
                  return value;
                },
                itemFilter: (Client? suggestion, String input) {
                  final String namePattern = (suggestion?.name ?? '')
                      .toLowerCase();
                  input = input.toLowerCase();

                  return namePattern.contains(input);
                },
                itemBuilder: (BuildContext context, Client? suggestion) =>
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
                            style: context.textTheme.bodyLarge,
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
                                    (suggestion?.phoneNumber.isNotBlank ??
                                        false)
                                    ? ' | '
                                    : '',
                              ),
                              TextSpan(text: suggestion?.name ?? ''),
                            ],
                          ),
                        ),
                      ),
                    ),
                labelWidget: RichText(
                  text: TextSpan(
                    text: LocaleKeys.client_name.tr(),
                    style: fieldLabelTextStyle,
                  ),
                ),
                suffixWidget: AnimatedSlidingSwitcher(
                  child: state.isSearchingClients
                      ? LoadingAnimationWidget.fourRotatingDots(
                          key: ValueKey('loading_indicator'),
                          size: 20,
                          color: context.appTheme.primaryColor,
                        )
                      : state.client?.name?.isNotEmpty ?? false
                      ? GestureDetector(
                          key: const ValueKey('clear_name_button'),
                          onTap: () {
                            if (!state.requestStatus.isLoading) {
                              widget.clientNameController.clear();
                              _newReservationCubit.setClientName('');
                            }
                          },
                          child: const ClearWidget(),
                        )
                      : kEmptyIcon,
                ),
              ),

              // Phone number
              Directionality(
                textDirection: TextDirection.ltr,
                child: CustomAutoCompleteTextField<Client?>(
                  enabled: !state.requestStatus.isLoading,
                  maxLength: selectedCountrySettings?.maxLength ?? 0,
                  errorText: LocaleKeys
                      .you_must_enter_the_phone_number_correctly
                      .tr(),
                  controller: widget.clientPhoneController,
                  errorTextDirection: context.isRtl ? TextDirection.rtl : null,
                  suggestions: state.clients,
                  textChanged: (String value) {
                    _newReservationCubit.searchClientsByPhone(value);
                  },
                  focusNode: widget.clientPhoneFocusNode,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.phone,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (String? value) {
                    final String name = widget.clientNameController.text.trim();
                    final String phone = widget.clientPhoneController.text
                        .trim();

                    // If user hasn't entered any client data, skip validation.
                    if (name.isEmpty && phone.isEmpty) {
                      return null;
                    }

                    // If user started entering client data, require phone.
                    if (phone.isEmpty) {
                      return LocaleKeys.please_enter_client_phone_number.tr();
                    }

                    return FormValidator.phoneNumber(
                      length: selectedCountrySettings?.maxLength ?? 0,
                      value: phone,
                      message: LocaleKeys
                          .you_must_enter_the_phone_number_correctly
                          .tr(),
                    );
                  },
                  itemSorter: (Client? a, Client? b) => a?.name == b?.name
                      ? 0
                      : (a?.name?.length ?? 0) > (b?.name?.length ?? 0)
                      ? -1
                      : 1,
                  itemSubmitted: (Client? value) {
                    widget.clientPhoneController.text =
                        value?.phoneNumber ?? '';
                    widget.clientNameController.text = value?.name ?? '';

                    final Country? extractedCountry =
                        CountryParser.tryParsePhoneCode(value?.dialCode ?? '');

                    if (extractedCountry != null) {
                      _newReservationCubit.setClientDialCode(extractedCountry);
                    }

                    _newReservationCubit.setClient(value);

                    return value;
                  },
                  itemFilter: (Client? suggestion, String input) {
                    final String phonePattern = (suggestion?.phoneNumber ?? '');

                    return phonePattern.contains(input);
                  },
                  itemBuilder: (BuildContext context, Client? suggestion) =>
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
                              style: context.textTheme.bodyLarge,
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
                                      (suggestion?.phoneNumber.isNotBlank ??
                                          false)
                                      ? ' | '
                                      : '',
                                ),
                                TextSpan(text: suggestion?.name ?? ''),
                              ],
                            ),
                          ),
                        ),
                      ),
                  labelWidget: RichText(
                    text: TextSpan(
                      text: LocaleKeys.phone_number.tr(),
                      style: fieldLabelTextStyle,
                      children: const <InlineSpan>[
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: kRedColor),
                        ),
                      ],
                    ),
                  ),
                  prefixWidget: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                    child: IntrinsicHeight(
                      child: Row(
                        spacing: 6,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          BlocBuilder<NewReservationCubit, NewReservationState>(
                            buildWhen:
                                (
                                  NewReservationState previous,
                                  NewReservationState current,
                                ) =>
                                    previous.selectedCountry !=
                                    current.selectedCountry,
                            builder:
                                (
                                  BuildContext context,
                                  NewReservationState state,
                                ) => DialPicker(
                                  listenable:
                                      CountryPreferencesService.instance,
                                  favoriteCountries: CountryPreferencesService
                                      .instance
                                      .favoriteCountries,
                                  selectedCountry: state.selectedCountry,
                                  onSelectCountry: (Country country) {
                                    _newReservationCubit.setClientDialCode(
                                      country,
                                    );
                                    CountryPreferencesService.instance
                                        .moveToTop(country.countryCode);
                                  },
                                ),
                          ),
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
                  suffixWidget: AnimatedSlidingSwitcher(
                    child: state.isSearchingClients
                        ? LoadingAnimationWidget.fourRotatingDots(
                            key: ValueKey('loading_indicator'),
                            size: 20,
                            color: context.appTheme.primaryColor,
                          )
                        : state.client?.phoneNumber?.isNotEmpty ?? false
                        ? GestureDetector(
                            key: const ValueKey('clear_phone_button'),
                            onTap: () {
                              if (!state.requestStatus.isLoading) {
                                widget.clientPhoneController.clear();
                                _newReservationCubit.setClientPhoneNumber('');
                              }
                            },
                            child: const ClearWidget(),
                          )
                        : kEmptyIcon,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
