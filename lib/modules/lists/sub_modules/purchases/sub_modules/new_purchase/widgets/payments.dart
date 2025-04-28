part of '../new_purchase_view.dart';

class Payments extends StatelessWidget {
  final Function(Purchase)? onPurchaseAdded;
  final GlobalKey<FormState> costForm;
  final TextEditingController cashController;
  final TextEditingController creditController;
  final FocusNode creditNode;
  final String currency;

  const Payments({
    required this.costForm,
    required this.cashController,
    required this.creditController,
    required this.creditNode,
    required this.currency,
    this.onPurchaseAdded,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final EdgeInsets pagePadding = const EdgeInsets.symmetric(horizontal: 0.0);
    final EdgeInsets rowPadding =
        const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0);
    final TextTheme textTheme = context.textTheme;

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
                    buildWhen: (
                      NewPurchaseState previous,
                      NewPurchaseState current,
                    ) =>
                        previous.requestStatus != current.requestStatus ||
                        previous.paymentMethod != current.paymentMethod,
                    builder: (
                      BuildContext context,
                      NewPurchaseState state,
                    ) =>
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
                                  .selectPaymentMethod(
                                    paymentMethod,
                                  );
                            }
                          },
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
                                  value: state.cost -
                                      (cash + credit == 0
                                          ? state.cost
                                          : (cash + credit)),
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
                          buildWhen: (
                            NewPurchaseState previous,
                            NewPurchaseState current,
                          ) =>
                              previous.paymentMethod != current.paymentMethod ||
                              previous.credit != current.credit ||
                              previous.cash != current.cash,
                          builder: (
                            BuildContext context,
                            NewPurchaseState state,
                          ) {
                            final double actualPrice = state.cost;
                            return Center(
                              child: state.paymentMethod.isCashAndCredit
                                  ? Row(
                                      children: <Widget>[
                                        // Cash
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
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
                                                  ),
                                                  kMandatoryField,
                                                ],
                                              ),
                                            ),
                                            suffixWidget: Text(
                                              currency,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                            ),
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                            ),
                                            textInputAction:
                                                TextInputAction.next,
                                            onEditingComplete: () =>
                                                creditNode.requestFocus(),
                                            onChanged: (String value) {
                                              if (!state
                                                  .requestStatus.isLoading) {
                                                final double cashValue =
                                                    double.tryParse(
                                                          value,
                                                        ) ??
                                                        0;
                                                if ((cashValue + state.credit) >
                                                    actualPrice) {
                                                  cashController.text =
                                                      (actualPrice -
                                                              state.credit)
                                                          .toString();
                                                  context
                                                      .read<NewPurchaseCubit>()
                                                      .updateCash(
                                                        actualPrice -
                                                            state.credit,
                                                      );
                                                } else {
                                                  context
                                                      .read<NewPurchaseCubit>()
                                                      .updateCash(
                                                        cashValue,
                                                      );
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
                                        kHorizontalSpace,

                                        // Credit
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
                                                    text:
                                                        LocaleKeys.credit.tr(),
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
                                                  ),
                                                  kMandatoryField,
                                                ],
                                              ),
                                            ),
                                            suffixWidget: Text(
                                              currency,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                            ),
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                            ),
                                            onChanged: (String value) {
                                              if (!state
                                                  .requestStatus.isLoading) {
                                                final double creditValue =
                                                    double.tryParse(
                                                          value,
                                                        ) ??
                                                        0;

                                                if ((state.cash + creditValue) >
                                                    actualPrice) {
                                                  creditController.text =
                                                      (actualPrice - state.cash)
                                                          .toString();

                                                  context
                                                      .read<NewPurchaseCubit>()
                                                      .updateCredit(
                                                        actualPrice -
                                                            state.cash,
                                                      );
                                                } else {
                                                  context
                                                      .read<NewPurchaseCubit>()
                                                      .updateCredit(
                                                        creditValue,
                                                      );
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
                                    )
                                  : BorderlessTextField(
                                      controller: creditController,
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: LocaleKeys.amount_paid.tr(),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                            ),
                                            kMandatoryField,
                                          ],
                                        ),
                                      ),
                                      onChanged: (String value) {
                                        if (!state.requestStatus.isLoading) {
                                          final double creditValue =
                                              double.tryParse(
                                                    value,
                                                  ) ??
                                                  0;

                                          if ((state.cash + creditValue) >
                                              actualPrice) {
                                            creditController.text =
                                                (actualPrice - state.cash)
                                                    .toString();

                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCredit(
                                                  actualPrice - state.cash,
                                                );
                                          } else {
                                            context
                                                .read<NewPurchaseCubit>()
                                                .updateCredit(
                                                  creditValue,
                                                );
                                          }
                                        }
                                      },
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      suffixWidget: Text(
                                        currency,
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                      inputFormatters: kPriceFormatter,
                                      validator: (String? value) =>
                                          FormValidator.required(
                                        value,
                                        LocaleKeys.enter_total_invoice_cost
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

          // Confirm button
          BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
            buildWhen: (
              NewPurchaseState previous,
              NewPurchaseState current,
            ) =>
                previous.requestStatus != current.requestStatus,
            builder: (BuildContext context, NewPurchaseState state) => Padding(
              padding: rowPadding,
              child: IndicatorButton(
                isLoading: state.requestStatus.isLoading,
                alignment: Alignment.bottomCenter,
                text: LocaleKeys.confirm.tr(),
                onLoadingText: LocaleKeys.confirming.tr(),
                onPressed: () async {
                  if (costForm.currentState?.validate() ?? false) {
                    await context
                        .read<NewPurchaseCubit>()
                        .createPurchase(
                          userId: GetIt.I<AppServices>().user!.id ?? '',
                          salonId: GetIt.I<AppServices>().salon!.id ?? '',
                        )
                        .then(
                          (Either<ApiException, Purchase> value) => value.fold(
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
                              context.router.popUntilRouteWithName(
                                PurchasesManagementRoute.name,
                              );
                            },
                          ),
                        );
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
