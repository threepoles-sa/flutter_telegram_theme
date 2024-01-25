import 'package:another_stepper/another_stepper.dart';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/new_purchase/cubit/new_purchase_cubit.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';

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
    final PageController pageController = PageController(initialPage: 0);
    final StackRouter appRouter = context.router;
    final TextStyle? fieldLabelTextStyle =
        textTheme.titleSmall?.copyWith(color: kDarkWhiteColor400);
    const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: 16.0);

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
                          iconWidget: getStepIndicator(state.activeIndex >= 0),
                        ),
                        StepperData(
                          title: StepperText(
                            LocaleKeys.products.tr(),
                            textStyle: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w400),
                          ),
                          iconWidget: getStepIndicator(state.activeIndex >= 1),
                        ),
                        StepperData(
                          title: StepperText(
                            LocaleKeys.the_pay.tr(),
                            textStyle: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w400),
                          ),
                          iconWidget: getStepIndicator(state.activeIndex == 2),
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
                            children: <Widget>[
                              // Date & Time of purchase.
                              Row(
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
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Next button.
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
                                  child: Text(LocaleKeys.adding_products.tr()),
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
                              // Products list.

                              // Add product button.
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: ElevatedButton(
                                  onPressed: () {},
                                  child: Text(
                                    LocaleKeys.add_product.tr(),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Next button.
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
