part of '../new_purchase_view.dart';

class Payments extends StatefulWidget {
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
  State<Payments> createState() => _PaymentsState();
}

class _PaymentsState extends State<Payments> {
  late FocusNode cashFocusNode;

  // Flags to track auto-filled state
  bool cashAutoFilled = false;
  bool creditAutoFilled = false;
  bool cashUserEdited = false;
  bool creditUserEdited = false;
  bool focusListenersAttached = false;

  // Store listener references for proper cleanup
  VoidCallback? _cashFocusListener;
  VoidCallback? _creditFocusListener;

  @override
  void initState() {
    super.initState();
    cashFocusNode = FocusNode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Attach focus listeners once when the widget is first built
    attachFocusListeners();
  }

  @override
  void dispose() {
    // Remove listeners before disposing
    if (_cashFocusListener != null) {
      cashFocusNode.removeListener(_cashFocusListener!);
    }
    if (_creditFocusListener != null) {
      widget.creditNode.removeListener(_creditFocusListener!);
    }
    cashFocusNode.dispose();
    super.dispose();
  }

  void attachFocusListeners() {
    if (focusListenersAttached) {
      return;
    }
    try {
      _cashFocusListener = () {
        if (cashFocusNode.hasFocus) {
          final NewPurchaseState state = context.read<NewPurchaseCubit>().state;
          final double actualPrice = state.cost;
          final double credit = state.credit;

          // Fill cash with remaining amount
          if (credit > 1 && widget.cashController.text.isEmpty) {
            final double suggestCash = (actualPrice - credit) < 1
                ? 0
                : (actualPrice - credit);
            widget.cashController.text = suggestCash.toString();
            context.read<NewPurchaseCubit>().updateCash(suggestCash);
            setState(() {
              cashAutoFilled = true;
              cashUserEdited = false;
            });
          }

          final String text = widget.cashController.text;
          widget.cashController.selection = TextSelection(
            baseOffset: 0,
            extentOffset: text.length,
          );
        }
      };
      cashFocusNode.addListener(_cashFocusListener!);

      _creditFocusListener = () {
        if (widget.creditNode.hasFocus) {
          final NewPurchaseState state = context.read<NewPurchaseCubit>().state;
          final double actualPrice = state.cost;
          final double cash = state.cash;

          // Fill credit with remaining amount
          if (cash > 1 && widget.creditController.text.isEmpty) {
            final double suggestCredit = (actualPrice - cash) < 1
                ? 0
                : (actualPrice - cash);
            widget.creditController.text = suggestCredit.toString();
            context.read<NewPurchaseCubit>().updateCredit(suggestCredit);
            setState(() {
              creditAutoFilled = true;
              creditUserEdited = false;
            });
          }

          final String text = widget.creditController.text;
          widget.creditController.selection = TextSelection(
            baseOffset: 0,
            extentOffset: text.length,
          );
        }
      };
      widget.creditNode.addListener(_creditFocusListener!);
    } catch (_) {}
    focusListenersAttached = true;
  }

  void handleCashChange(String value, NewPurchaseState state) {
    final double actualPrice = state.cost;
    final double cashValue = double.tryParse(value) ?? 0;
    final double creditValue = state.credit;

    // Ensure cash doesn't exceed actual price or leave room for existing credit
    final double maxCashAllowed = creditUserEdited
        ? (actualPrice - creditValue).clamp(0.0, actualPrice)
        : actualPrice;
    final double constrainedCashValue = cashValue.clamp(0.0, maxCashAllowed);

    setState(() {
      cashUserEdited = value.isNotEmpty;
    });

    // Update controller if value was constrained
    if (constrainedCashValue != cashValue && cashValue > 0) {
      widget.cashController.text = constrainedCashValue.toString();
      widget.cashController.selection = TextSelection.fromPosition(
        TextPosition(offset: widget.cashController.text.length),
      );
    }

    context.read<NewPurchaseCubit>().updateCash(constrainedCashValue);

    // Real-time auto-fill credit field if not manually edited
    if (!creditUserEdited && state.paymentMethod.isCashAndCredit) {
      final double remainingCredit = (actualPrice - constrainedCashValue).clamp(
        0.0,
        actualPrice,
      );

      // Only fill if there's a meaningful remainder and the field is empty
      if (remainingCredit > 0 && widget.creditController.text.isEmpty) {
        widget.creditController.text = remainingCredit.toString();
        context.read<NewPurchaseCubit>().updateCredit(remainingCredit);
        setState(() {
          creditAutoFilled = true;
        });
      } else if (remainingCredit == 0) {
        widget.creditController.text = '';
        context.read<NewPurchaseCubit>().updateCredit(0);
        setState(() {
          creditAutoFilled = false;
        });
      } else if (creditAutoFilled) {
        // Update auto-filled value in real-time
        widget.creditController.text = remainingCredit.toString();
        context.read<NewPurchaseCubit>().updateCredit(remainingCredit);
      }
    }
  }

  void handleCreditChange(String value, NewPurchaseState state) {
    final double actualPrice = state.cost;
    final double creditValue = double.tryParse(value) ?? 0;
    final double cashValue = state.cash;

    // Ensure credit doesn't exceed actual price or leave room for existing cash
    final double maxCreditAllowed = cashUserEdited
        ? (actualPrice - cashValue).clamp(0.0, actualPrice)
        : actualPrice;
    final double constrainedCreditValue = creditValue.clamp(
      0.0,
      maxCreditAllowed,
    );

    setState(() {
      creditUserEdited = value.isNotEmpty;
    });

    // Update controller if value was constrained
    if (constrainedCreditValue != creditValue && creditValue > 0) {
      widget.creditController.text = constrainedCreditValue.toString();
      widget.creditController.selection = TextSelection.fromPosition(
        TextPosition(offset: widget.creditController.text.length),
      );
    }

    context.read<NewPurchaseCubit>().updateCredit(constrainedCreditValue);

    // Real-time auto-fill cash field if not manually edited
    if (!cashUserEdited && state.paymentMethod.isCashAndCredit) {
      final double remainingCash = (actualPrice - constrainedCreditValue).clamp(
        0.0,
        actualPrice,
      );

      // Only fill if there's a meaningful remainder and the field is empty
      if (remainingCash > 0 && widget.cashController.text.isEmpty) {
        widget.cashController.text = remainingCash.toString();
        context.read<NewPurchaseCubit>().updateCash(remainingCash);
        setState(() {
          cashAutoFilled = true;
        });
      } else if (remainingCash == 0) {
        widget.cashController.text = '';
        context.read<NewPurchaseCubit>().updateCash(0);
        setState(() {
          cashAutoFilled = false;
        });
      } else if (cashAutoFilled) {
        // Update auto-filled value in real-time
        widget.cashController.text = remainingCash.toString();
        context.read<NewPurchaseCubit>().updateCash(remainingCash);
      }
    }
  }

  void handlePaymentMethodChange(
    PaymentMethod paymentMethod,
    NewPurchaseState state,
  ) {
    // Capture previous values & edited flags before clearing.
    // Prefer the current controller text (so typed-but-not-yet-applied values are kept),
    // fall back to bloc state when controller is empty/invalid.
    final double prevCash =
        double.tryParse(widget.cashController.text) ?? state.cash;
    final double prevCredit =
        double.tryParse(widget.creditController.text) ?? state.credit;
    final bool prevCashUserEdited = cashUserEdited;
    final bool prevCreditUserEdited = creditUserEdited;
    final PaymentMethod prevSelectedPaymentMethod = state.paymentMethod;
    final double actualPrice = state.cost;

    // Clear controllers
    widget.cashController.clear();
    widget.creditController.clear();

    // Reset auto-fill flags when payment method changes
    setState(() {
      cashAutoFilled = false;
      creditAutoFilled = false;
      cashUserEdited = false;
      creditUserEdited = false;
    });

    // Note: We don't call selectPaymentMethod here because it resets values to 0
    // Instead, we'll update the payment method along with the calculated values below

    // If only one method is available, decide cleanly what value to show.
    if (!paymentMethod.isCashAndCredit) {
      final bool toCash = paymentMethod.isCash;
      final bool prevWasCombined = prevSelectedPaymentMethod.isCashAndCredit;
      final bool prevWasCashOnly = prevSelectedPaymentMethod.isCash;
      final bool prevWasCreditOnly = prevSelectedPaymentMethod.isCredit;

      if (toCash) {
        double newCash = 0;
        if (prevWasCombined) {
          // From combined -> set to the sum of previous cash+credit (clamped to actualPrice)
          final double combinedTotal = (prevCash + prevCredit).clamp(
            0.0,
            actualPrice,
          );
          if (combinedTotal > 0) {
            newCash = combinedTotal;
            widget.cashController.text = combinedTotal.toString();
            setState(() {
              cashAutoFilled = true;
            });
          } else {
            // if sum is zero (both empty), fill full actualPrice
            newCash = actualPrice;
            widget.cashController.text = actualPrice.toString();
            setState(() {
              cashAutoFilled = true;
            });
          }
        } else if (prevWasCashOnly) {
          // Restore previous cash as-is (even empty)
          if (prevCash > 0) {
            newCash = prevCash;
            widget.cashController.text = prevCash.toString();
            setState(() {
              cashUserEdited = prevCashUserEdited;
              cashAutoFilled = !prevCashUserEdited;
            });
          } else {
            // Keep cash at 0, don't fill with actualPrice
            newCash = 0;
            setState(() {
              cashUserEdited = prevCashUserEdited;
              cashAutoFilled = false;
            });
          }
        } else if (prevWasCreditOnly) {
          // Use previous credit as starting cash
          if (prevCredit > 0) {
            newCash = prevCredit;
            widget.cashController.text = prevCredit.toString();
            setState(() {
              cashUserEdited = prevCreditUserEdited;
              cashAutoFilled = !prevCreditUserEdited;
            });
          } else {
            // When credit was empty, keep cash at 0
            newCash = 0;
            setState(() {
              cashAutoFilled = false;
            });
          }
        }
        // Update payment method and cash value together
        context.read<NewPurchaseCubit>().selectPaymentMethodWithValues(
          paymentMethod: paymentMethod,
          cash: newCash,
          credit: 0,
        );
      } else {
        // switching to credit-only
        double newCredit = 0;
        if (prevWasCombined) {
          // From combined -> set to the sum of previous cash+credit (clamped to actualPrice)
          final double combinedTotal = (prevCash + prevCredit).clamp(
            0.0,
            actualPrice,
          );
          if (combinedTotal > 0) {
            newCredit = combinedTotal;
            widget.creditController.text = combinedTotal.toString();
            setState(() {
              creditAutoFilled = true;
            });
          } else {
            newCredit = actualPrice;
            widget.creditController.text = actualPrice.toString();
            setState(() {
              creditAutoFilled = true;
            });
          }
        } else if (prevWasCreditOnly) {
          // Restore previous credit as-is (even empty)
          if (prevCredit > 0) {
            newCredit = prevCredit;
            widget.creditController.text = prevCredit.toString();
            setState(() {
              creditUserEdited = prevCreditUserEdited;
              creditAutoFilled = !prevCreditUserEdited;
            });
          } else {
            // Keep credit at 0, don't fill with actualPrice
            newCredit = 0;
            setState(() {
              creditUserEdited = prevCreditUserEdited;
              creditAutoFilled = false;
            });
          }
        } else if (prevWasCashOnly) {
          // Use previous cash as starting credit
          if (prevCash > 0) {
            newCredit = prevCash;
            widget.creditController.text = prevCash.toString();
            setState(() {
              creditUserEdited = prevCashUserEdited;
              creditAutoFilled = !prevCashUserEdited;
            });
          } else {
            // When cash was empty, keep credit at 0
            newCredit = 0;
            setState(() {
              creditAutoFilled = false;
            });
          }
        }
        // Update payment method and credit value together
        context.read<NewPurchaseCubit>().selectPaymentMethodWithValues(
          paymentMethod: paymentMethod,
          cash: 0,
          credit: newCredit,
        );
      }
    } else {
      // For combined payment method, just update the payment method
      context.read<NewPurchaseCubit>().selectPaymentMethodWithValues(
        paymentMethod: paymentMethod,
        cash: 0,
        credit: 0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets pagePadding = const EdgeInsets.symmetric(horizontal: 0.0);
    final EdgeInsets rowPadding = const EdgeInsets.symmetric(
      vertical: 8.0,
      horizontal: 16.0,
    );
    final TextTheme textTheme = context.textTheme;

    final TextStyle? fieldLabelTextStyle = context.textTheme.bodyLarge
        ?.copyWith(color: context.appColors.onSurfaceSecondary);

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
                            previous.paymentMethod != current.paymentMethod ||
                            previous.moduleStatus != current.moduleStatus,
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
                                  handlePaymentMethodChange(
                                    paymentMethod,
                                    state,
                                  );
                                  // Analytics event for payment method selection
                                  widget.eventSender?.addEvent(
                                    AnalyticsEvent(
                                      widget.eventTags.itemClicked,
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
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  border: Border.all(
                                    color: isSelected
                                        ? context.appColors.primary
                                        : context.appColors.outline,
                                  ),
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(color: Colors.transparent),
                                  ],
                                  color: isSelected
                                      ? context.appColors.infoCardHeader
                                      : context.appColors.surface,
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
                                          color:
                                              context.appColors.onSurfaceHint,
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
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                          border: Border.all(color: context.appColors.outline),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(color: Colors.transparent),
                          ],
                          color: context.appColors.surface,
                        ),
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
                                    color: context.appColors.onSurfaceHint,
                                  ),
                                ),
                                MoneyText(
                                  currency: widget.currency,
                                  value: state.cost,
                                  valueStyle: textTheme.bodyLarge?.copyWith(
                                    color: context.appColors.onSurfaceHint,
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
                                    color: context.appColors.onSurfaceHint,
                                  ),
                                ),
                                MoneyText(
                                  currency: widget.currency,
                                  value: state.cost - (cash + credit),
                                  valueStyle: textTheme.bodyLarge?.copyWith(
                                    color: context.appColors.onSurfaceHint,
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
                        key: widget.costForm,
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
                                      focusNode: cashFocusNode,
                                      controller: widget.cashController,
                                      inputFormatters: kPriceFormatter,
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: LocaleKeys.cash.tr(),
                                              style: fieldLabelTextStyle,
                                            ),
                                            kMandatoryField,
                                            if (cashAutoFilled &&
                                                !cashUserEdited)
                                              TextSpan(
                                                text:
                                                    ' (${LocaleKeys.auto.tr()})',
                                                style: context
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .primary,
                                                      fontStyle:
                                                          FontStyle.italic,
                                                    ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      suffixWidget: MoneyText(
                                        currency: widget.currency,
                                        value: null,

                                        currencyStyle: context
                                            .appTextStyles
                                            .button
                                            .copyWith(
                                              color: context
                                                  .appColors
                                                  .onSurfaceHint,
                                            ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      textInputAction: TextInputAction.next,
                                      onEditingComplete: () =>
                                          widget.creditNode.requestFocus(),
                                      onChanged: (String value) {
                                        if (!state.requestStatus.isLoading) {
                                          handleCashChange(value, state);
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
                                      focusNode: widget.creditNode,
                                      inputFormatters: kPriceFormatter,
                                      controller: widget.creditController,
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: LocaleKeys.credit.tr(),
                                              style: fieldLabelTextStyle,
                                            ),
                                            kMandatoryField,
                                            if (creditAutoFilled &&
                                                !creditUserEdited)
                                              TextSpan(
                                                text:
                                                    ' (${LocaleKeys.auto.tr()})',
                                                style: context
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: kPrimaryColor,
                                                      fontStyle:
                                                          FontStyle.italic,
                                                    ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      suffixWidget: MoneyText(
                                        currency: widget.currency,
                                        value: null,

                                        currencyStyle: context
                                            .appTextStyles
                                            .button
                                            .copyWith(
                                              color: context
                                                  .appColors
                                                  .onSurfaceHint,
                                            ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onChanged: (String value) {
                                        if (!state.requestStatus.isLoading) {
                                          handleCreditChange(value, state);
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
                    if (widget.costForm.currentState?.validate() ?? false) {
                      // Analytics event for confirm button
                      widget.eventSender?.addEvent(
                        AnalyticsEvent(
                          widget.eventTags.purchaseCompleted,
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
                                widget.onPurchaseAdded?.call(r);
                                CustomSnackBar.successful(
                                  context,
                                  message: LocaleKeys
                                      .the_new_purchase_invoice_successfully_saved
                                      .tr(),
                                );
                                context.router.popUntilRoot();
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
