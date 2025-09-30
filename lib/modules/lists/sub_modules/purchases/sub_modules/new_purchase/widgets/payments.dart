part of '../new_purchase_view.dart';

class Payments extends StatelessWidget {
  final Function(Purchase)? onPurchaseAdded;
  final GlobalKey<FormState> costForm;
  final TextEditingController cashController;
  final TextEditingController creditController;
  final FocusNode creditNode;
  final String currency;
  final EventSender? eventSender;
  final ShareekEventTags eventTags;

  const Payments({
    required this.costForm,
    required this.cashController,
    required this.creditController,
    required this.creditNode,
    required this.currency,
    required this.eventSender,
    required this.eventTags,
    this.onPurchaseAdded,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final EdgeInsets pagePadding = const EdgeInsets.symmetric(horizontal: 0.0);
    final EdgeInsets rowPadding = const EdgeInsets.symmetric(
      vertical: 8.0,
      horizontal: 16.0,
    );
    final TextTheme textTheme = context.textTheme;

    final TextStyle? fieldLabelTextStyle = context.textTheme.bodyLarge
        ?.copyWith(color: kBlackColor900);

    return Padding(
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
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  height: 60,
                  child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                    buildWhen:
                        (NewPurchaseState previous, NewPurchaseState current) =>
                            previous.requestStatus != current.requestStatus ||
                            previous.paymentMethod != current.paymentMethod,
                    builder: (BuildContext context, NewPurchaseState state) =>
                        ListView(
                          scrollDirection: Axis.horizontal,
                          children: PaymentMethod.values.map((
                            PaymentMethod paymentMethod,
                          ) {
                            final bool isSelected =
                                paymentMethod == state.paymentMethod;
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (!state.requestStatus.isLoading) {
                                  cashController.clear();
                                  creditController.clear();
                                  context
                                      .read<NewPurchaseCubit>()
                                      .selectPaymentMethod(paymentMethod);
                                  // Analytics event for payment method selection
                                  eventSender?.addEvent(
                                    AnalyticsEvent(
                                      eventTags.itemClicked,
                                      properties: <String, dynamic>{
                                        'item_name': 'payment_method',
                                        'action': 'select',
                                        'method': paymentMethod.name,
                                      },
                                    ),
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
                                    IgnorePointer(
                                      child: OutlineRadioButton<PaymentMethod>(
                                        value: paymentMethod,
                                        groupValue: state.paymentMethod,
                                        onChanged:
                                            (PaymentMethod? paymentMethod) {},
                                      ),
                                    ),

                                    Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        end: 8.0,
                                      ),
                                      child: Text(
                                        paymentMethod.name.tr(),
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
              ),

              // Cost and discount table
              BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                buildWhen:
                    (NewPurchaseState previous, NewPurchaseState current) =>
                        previous.credit != current.credit ||
                        previous.cash != current.cash ||
                        previous.products != current.products,
                builder: (BuildContext context, NewPurchaseState state) {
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  LocaleKeys.price.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kDarkWhiteColor500,
                                  ),
                                ),
                                MoneyText(
                                  currency: currency,
                                  value: state.cost,
                                  valueStyle: textTheme.bodyLarge?.copyWith(
                                    color: kDarkWhiteColor500,
                                  ),
                                ),
                              ],
                            ),

                            // Discount row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  LocaleKeys.discount.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kDarkWhiteColor500,
                                  ),
                                ),
                                MoneyText(
                                  currency: currency,
                                  value: state.cost - (cash + credit),
                                  valueStyle: textTheme.bodyLarge?.copyWith(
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
                        child: BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                          buildWhen:
                              (
                                NewPurchaseState previous,
                                NewPurchaseState current,
                              ) =>
                                  previous.paymentMethod !=
                                      current.paymentMethod ||
                                  previous.credit != current.credit ||
                                  previous.cash != current.cash,
                          builder: (BuildContext context, NewPurchaseState state) {
                            final double actualPrice = state.cost;
                            final bool showCashField =
                                state.paymentMethod.isCashAndCredit ||
                                state.paymentMethod.isCash;
                            final bool showCreditField =
                                state.paymentMethod.isCashAndCredit ||
                                state.paymentMethod.isCredit;
                            return Row(
                              spacing: 20,
                              children: <Widget>[
                                // Cash
                                if (showCashField)
                                  Expanded(
                                    flex: 1,
                                    child: BorderlessTextField(
                                      controller: cashController,
                                      inputFormatters: kPriceFormatter,
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: LocaleKeys.cash.tr(),
                                              style: fieldLabelTextStyle,
                                            ),
                                            kMandatoryField,
                                          ],
                                        ),
                                      ),
                                      suffixWidget: Text(
                                        currency,
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      textInputAction: TextInputAction.next,
                                      onEditingComplete: () =>
                                          creditNode.requestFocus(),
                                      onChanged: (String value) {
                                        if (!state.requestStatus.isLoading) {
                                          final double? cashValue =
                                              double.tryParse(value);
                                          final double creditValue =
                                              state.credit;

                                          if (cashValue == null) {
                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCash(0);
                                          } else if (cashValue + creditValue >
                                              actualPrice) {
                                            cashController.text =
                                                (actualPrice - creditValue)
                                                    .toString();
                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCash(
                                                  actualPrice - creditValue,
                                                );
                                          } else {
                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCash(cashValue);
                                          }
                                        }
                                      },
                                      validator: (String? value) =>
                                          FormValidator.required(
                                            value,
                                            LocaleKeys.enter_total_cash_cost
                                                .tr(),
                                          ),
                                    ),
                                  ),

                                // Credit
                                if (showCreditField)
                                  Expanded(
                                    flex: 1,
                                    child: BorderlessTextField(
                                      focusNode: creditNode,
                                      inputFormatters: kPriceFormatter,
                                      controller: creditController,
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: LocaleKeys.credit.tr(),
                                              style: fieldLabelTextStyle,
                                            ),
                                            kMandatoryField,
                                          ],
                                        ),
                                      ),
                                      suffixWidget: MoneyText(
                                        currency: currency,
                                        value: null,
                                        currencyStyle: textTheme.headlineLarge
                                            ?.copyWith(
                                              color: kDarkWhiteColor500,
                                            ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onChanged: (String value) {
                                        if (!state.requestStatus.isLoading) {
                                          final double? creditValue =
                                              double.tryParse(value);
                                          final double cashValue = state.cash;

                                          if (creditValue == null) {
                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCredit(0);
                                          } else if (creditValue + cashValue >
                                              actualPrice) {
                                            creditController.text =
                                                (actualPrice - cashValue)
                                                    .toString();
                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCredit(
                                                  actualPrice - cashValue,
                                                );
                                          } else {
                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCredit(creditValue);
                                          }
                                        }
                                      },
                                      validator: (String? value) =>
                                          FormValidator.required(
                                            value,
                                            LocaleKeys.enter_total_credit_cost
                                                .tr(),
                                          ),
                                    ),
                                  ),
                              ],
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

          // Confirm button
          BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
            buildWhen: (NewPurchaseState previous, NewPurchaseState current) =>
                previous.requestStatus != current.requestStatus,
            builder: (BuildContext context, NewPurchaseState state) => Padding(
              padding: rowPadding,
              child: SafeArea(
                top: false,
                child: IndicatorButton(
                  isLoading: state.requestStatus.isLoading,
                  alignment: Alignment.bottomCenter,
                  text: LocaleKeys.confirm.tr(),
                  onLoadingText: LocaleKeys.confirming.tr(),
                  onPressed: () async {
                    if (state.requestStatus.isLoading) {
                      return;
                    }
                    if (costForm.currentState?.validate() ?? false) {
                      // Analytics event for confirm button
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTags.purchaseCompleted,
                          properties: <String, dynamic>{
                            'item_name': 'purchase',
                            'action': 'confirm',
                            'payment_method': state.paymentMethod.name,
                            'cash': state.cash,
                            'credit': state.credit,
                            'total': state.cost,
                          },
                        ),
                      );
                      await context
                          .read<NewPurchaseCubit>()
                          .createPurchase(
                            userId: GetIt.I<AppServices>().user!.id ?? '',
                            salonId: GetIt.I<AppServices>().salon!.id ?? '',
                          )
                          .then(
                            (
                              Either<ApiException, Purchase> value,
                            ) => value.fold(
                              (ApiException l) => CustomSnackBar.error(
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
                                context.router.popUntilRoot();
                                context.router.navigate(
                                  NavigationBarRoute(
                                    children: <PageRouteInfo<Object?>>[
                                      const PurchasesManagementBaseRoute(
                                        children: <PageRouteInfo<Object?>>[
                                          PurchasesManagementRoute(),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
