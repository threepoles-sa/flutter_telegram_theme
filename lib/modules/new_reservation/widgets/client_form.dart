part of '../new_reservation_view.dart';

class ClientForm extends StatelessWidget {
  const ClientForm({
    required this.clientFormKey,
    required this.clientNameController,
    required this.clientPhoneController,
    required this.clientPhoneFocusNode,
    // required this.clientNameAutoCompleteKey,
    // required this.clientPhoneAutoCompleteKey,
    required this.widgetPadding,
    super.key,
  });

  final GlobalKey<FormState> clientFormKey;
  final TextEditingController clientNameController;
  final TextEditingController clientPhoneController;
  final FocusNode clientPhoneFocusNode;
  // final GlobalKey<AutoCompleteTextFieldState<Client?>>
  //     clientNameAutoCompleteKey;
  // final GlobalKey<AutoCompleteTextFieldState<Client?>>
  //     clientPhoneAutoCompleteKey;

  final EdgeInsetsGeometry widgetPadding;

  @override
  Widget build(BuildContext context) => Form(
        key: clientFormKey,
        child: Padding(
          padding: widgetPadding,
          child: BlocBuilder<NewReservationCubit, NewReservationState>(
            buildWhen: (
              NewReservationState previous,
              NewReservationState current,
            ) =>
                previous.requestStatus != current.requestStatus ||
                previous.selectedCountry != current.selectedCountry ||
                previous.clients != current.clients ||
                previous.client != current.client ||
                previous.isClintDataEnabled != current.isClintDataEnabled,
            builder: (
              BuildContext context,
              NewReservationState state,
            ) {
              final intl_countries.Country? selectedCountrySettings =
                  state.selectedCountry.intlCountry;
              final bool isLoading = state.requestStatus.isLoading;

              logger.i('All clients: ${state.clients.length}');

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => isLoading
                        ? null
                        : context
                            .read<NewReservationCubit>()
                            .updateClintAvailability(),
                    child: Row(
                      children: <Widget>[
                        Checkbox(
                          value: state.isClintDataEnabled,
                          onChanged: (
                            bool? value,
                          ) =>
                              isLoading
                                  ? null
                                  : context
                                      .read<NewReservationCubit>()
                                      .updateClintAvailability(),
                        ),
                        Text(
                          LocaleKeys.customer_information.tr(),
                          style: context.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  if (state.isClintDataEnabled) ...<Widget>[
                    // Client name with autocomplete
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: CustomAutoCompleteTextField<Client?>(
                        // autoCompleteFieldKey: clientNameAutoCompleteKey,
                        enabled: !isLoading,
                        suggestions: state.clients,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        controller: clientNameController,
                        textChanged: (String value) => context
                            .read<NewReservationCubit>()
                            .setClientName(value),
                        itemSorter: (Client? a, Client? b) => a?.name == b?.name
                            ? 0
                            : (a?.name?.length ?? 0) > (b?.name?.length ?? 0)
                                ? -1
                                : 1,
                        itemSubmitted: (Client? value) {
                          clientNameController.text = value?.name ?? '';
                          clientPhoneController.text = value?.phoneNumber ?? '';

                          final Country? extractedCountry =
                              CountryParser.tryParsePhoneCode(
                            value?.dialCode ?? '',
                          );

                          if (extractedCountry != null) {
                            context
                                .read<NewReservationCubit>()
                                .setClientDialCode(
                                  extractedCountry,
                                );
                          }

                          context.read<NewReservationCubit>().setClient(value);
                          return value;
                        },
                        itemFilter: (Client? suggestion, String input) {
                          final String namePattern =
                              (suggestion?.name ?? '').toLowerCase();
                          input = input.toLowerCase();

                          return namePattern.contains(input);
                        },
                        itemBuilder:
                            (BuildContext context, Client? suggestion) =>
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
                                    text: suggestion?.fullPhoneNumber
                                            .formatPhoneNumber ??
                                        '',
                                  ),
                                  TextSpan(
                                    text: (suggestion?.phoneNumber.isNotBlank ??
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
                            text: LocaleKeys.client_name.tr(),
                            style: context.textTheme.titleMedium?.copyWith(
                              color: kDarkWhiteColor400,
                            ),
                          ),
                        ),
                        suffixWidget: state.client?.name?.isNotEmpty ?? false
                            ? GestureDetector(
                                onTap: () {
                                  if (!state.requestStatus.isLoading) {
                                    clientNameController.clear();
                                    context
                                        .read<NewReservationCubit>()
                                        .setClientName('');
                                  }
                                },
                                child: const ClearWidget(),
                              )
                            : kEmptyIcon,
                      ),
                    ),

                    // Phone number
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: CustomAutoCompleteTextField<Client?>(
                          // autoCompleteFieldKey: clientPhoneAutoCompleteKey,
                          enabled: !state.requestStatus.isLoading,
                          maxLength: selectedCountrySettings?.maxLength ?? 0,
                          errorText: LocaleKeys
                              .you_must_enter_the_phone_number_correctly
                              .tr(),
                          controller: clientPhoneController,
                          errorTextDirection:
                              context.isRtl ? TextDirection.rtl : null,
                          suggestions: state.clients,
                          textChanged: (String value) => context
                              .read<NewReservationCubit>()
                              .setClientPhoneNumber(value),
                          focusNode: clientPhoneFocusNode,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.phone,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (String? value) =>
                              FormValidator.phoneNumber(
                            length: selectedCountrySettings?.maxLength ?? 0,
                            value: clientPhoneController.text,
                            message: LocaleKeys
                                .you_must_enter_the_phone_number_correctly
                                .tr(),
                          ),
                          itemSorter: (Client? a, Client? b) => a?.name ==
                                  b?.name
                              ? 0
                              : (a?.name?.length ?? 0) > (b?.name?.length ?? 0)
                                  ? -1
                                  : 1,
                          itemSubmitted: (Client? value) {
                            clientPhoneController.text =
                                value?.phoneNumber ?? '';
                            clientNameController.text = value?.name ?? '';

                            final Country? extractedCountry =
                                CountryParser.tryParsePhoneCode(
                              value?.dialCode ?? '',
                            );

                            if (extractedCountry != null) {
                              context
                                  .read<NewReservationCubit>()
                                  .setClientDialCode(
                                    extractedCountry,
                                  );
                            }

                            context
                                .read<NewReservationCubit>()
                                .setClient(value);

                            return value;
                          },
                          itemFilter: (Client? suggestion, String input) {
                            final String phonePattern =
                                (suggestion?.phoneNumber ?? '');

                            return phonePattern.contains(input);
                          },
                          itemBuilder:
                              (BuildContext context, Client? suggestion) =>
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
                          labelWidget: RichText(
                            text: TextSpan(
                              text: LocaleKeys.phone_number.tr(),
                              style: context.textTheme.titleMedium?.copyWith(
                                color: kDarkWhiteColor400,
                              ),
                              children: const <InlineSpan>[
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(
                                    color: kRedColor,
                                  ),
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
                                  BlocBuilder<NewReservationCubit,
                                      NewReservationState>(
                                    buildWhen: (
                                      NewReservationState previous,
                                      NewReservationState current,
                                    ) =>
                                        previous.selectedCountry !=
                                        current.selectedCountry,
                                    builder: (
                                      BuildContext context,
                                      NewReservationState state,
                                    ) =>
                                        DialPicker(
                                      selectedCountry: state.selectedCountry,
                                      onSelectCountry: (Country country) {
                                        context
                                            .read<NewReservationCubit>()
                                            .setClientDialCode(country);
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
                          suffixWidget:
                              state.client?.phoneNumber?.isNotEmpty ?? false
                                  ? GestureDetector(
                                      onTap: () {
                                        if (!state.requestStatus.isLoading) {
                                          clientPhoneController.clear();
                                          context
                                              .read<NewReservationCubit>()
                                              .setClientPhoneNumber('');
                                        }
                                      },
                                      child: const ClearWidget(),
                                    )
                                  : kEmptyIcon,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      );
}
