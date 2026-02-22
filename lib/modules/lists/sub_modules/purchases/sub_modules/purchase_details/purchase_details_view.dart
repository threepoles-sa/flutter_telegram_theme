import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/sub_modules/purchase_details/cubit/purchase_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/product_card.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/product.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class PurchaseDetailsView extends StatefulWidget {
  final String id;
  final Purchase? purchase; // Optional purchase data for in-app navigation
  final void Function(Purchase updatedPurchase)? onPurchaseUpdated;
  final Function(Purchase)? onPurchaseAdded;

  const PurchaseDetailsView({
    @PathParam('id') required this.id,
    this.purchase, // Optional - when provided, skips API call
    this.onPurchaseUpdated,
    this.onPurchaseAdded,
    super.key,
  });

  @override
  State<PurchaseDetailsView> createState() => _PurchaseDetailsViewState();
}

class _PurchaseDetailsViewState extends State<PurchaseDetailsView> {
  final AppServices appServices = GetIt.I.get<AppServices>();

  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  late User currentUser;
  late Salon salon;
  final EdgeInsetsGeometry cardPadding = const EdgeInsets.symmetric(
    vertical: 12,
  );

  late PurchasesRepository purchasesRepository;
  late UserRepository userRepository;

  @override
  void initState() {
    super.initState();
    currentUser = appServices.user ?? kNullUser;
    salon = appServices.salon ?? kNullSalon;
    purchasesRepository = PurchasesRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      userId: currentUser.id,
      salonId: appServices.salon?.id ?? '',
    );
    userRepository = UserRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      userId: currentUser.id,
      salonId: appServices.salon?.id ?? '',
    );
  }

  void _markPurchaseStale() {
    if (GetIt.I.isRegistered<RefreshManager>()) {
      GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
        StaleKey.home,
        StaleKey.purchasesManagement,
      ]);
    }
  }

  bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
    action: FunctionAction.other,
    showSheet: true,
    context: context,
  );
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.invoice_summary.tr()),
          automaticallyImplyLeading: context.isMobile,
          leading: context.isMobile
              ? NavigationHelper.buildBackButton(context)
              : null,
        ),
        body: MultiBlocProvider(
          // KEY: Force rebuild when ID changes to reinitialize the cubit
          key: ValueKey<String>(widget.id),
          providers: <BlocProvider<dynamic>>[
            BlocProvider<PurchaseDetailsCubit>(
              create: (BuildContext context) => PurchaseDetailsCubit(
                purchasesRepository: purchasesRepository,
                userRepository: userRepository,
              )..init(widget.id, initialPurchase: widget.purchase),
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple3<String, String, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple3<String, String, Currency?>(
                  state.userPreferences.timeFormat,
                  state.userPreferences.dateFormat,
                  state.salonSettings?.currency,
                ),
            builder: (BuildContext context, Tuple3<String, String, Currency?> settings) {
              final String timeFormat = settings.value1;
              final String dateFormat = settings.value2;
              final String currency = settings.value3?.code ?? '';
              final String languageCode = context.languageCode;

              return BlocBuilder<PurchaseDetailsCubit, PurchaseDetailsState>(
                builder: (BuildContext context, PurchaseDetailsState state) {
                  // Handle error state
                  if (state.requestStatus == RequestStatus.failure) {
                    return ErrorStateWidget(
                      onRetry: () =>
                          context.read<PurchaseDetailsCubit>().init(widget.id),
                    );
                  }

                  // Handle loading state
                  if (state.requestStatus == RequestStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final Purchase purchase = state.purchase!;
                  final User beneficiary = purchase.beneficiary ?? kNullUser;
                  final User createdBy = purchase.createdBy ?? kNullUser;
                  final bool isCash = purchase.paymentMethod.isCash;
                  final bool isCredit = purchase.paymentMethod.isCredit;
                  final bool isCashCredit =
                      purchase.paymentMethod.isCashAndCredit;

                  // Beneficiary variables
                  final String beneficiaryName = beneficiary.name;
                  final String beneficiaryPhoneNumber =
                      beneficiary.fullPhoneNumber.formatPhoneNumber;

                  final String? beneficiaryImagePath = beneficiary.imgUrl;

                  // badge variables
                  Color badgeColor = kLightGreenColor;
                  String badgeString = LocaleKeys.confirmed.tr();

                  // Check the purchase status
                  if (purchase.status.isCanceled) {
                    badgeColor = kRed300;
                    badgeString = LocaleKeys.cancelled.tr();
                  }

                  return Column(
                    children: <Widget>[
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 80),
                          children: <Widget>[
                            // 1. User details
                            InfoCard(
                              margin: cardPadding,
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    LocaleKeys.user_data.tr(),
                                    style: textTheme.titleMedium,
                                  ),
                                ],
                              ),
                              body: Row(
                                spacing: 12,
                                children: <Widget>[
                                  // User image
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: kWhiteColor,
                                        width: 2,
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 34,
                                      backgroundColor: kWhiteColor200,
                                      backgroundImage:
                                          beneficiaryImagePath.isBlank
                                          ? kPersonPlaceholder.image
                                          : CachedNetworkImageProvider(
                                              beneficiaryImagePath ?? '',
                                            ),
                                    ),
                                  ),
                                  Column(
                                    spacing: 8,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        beneficiaryName,
                                        style: textTheme.titleMedium,
                                      ),
                                      Text(
                                        beneficiaryPhoneNumber,
                                        style: textTheme.bodyLarge,
                                        textDirection: TextDirection.ltr,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // 2. Purchase details
                            InfoCard(
                              bodyPadding: EdgeInsets.zero,
                              margin: cardPadding,
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    LocaleKeys.invoice_details.tr(),
                                    style: textTheme.titleMedium,
                                  ),
                                  Text(
                                    purchase.id != null
                                        ? '#${purchase.id}'
                                        : '',
                                    style: textTheme.titleMedium,
                                  ),
                                ],
                              ),
                              body: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SimpleTableRow(
                                    title: LocaleKeys.created_by.tr(),
                                    value: createdBy.name,
                                  ),
                                  // Reservation status
                                  SimpleTableRow(
                                    title: LocaleKeys.reservation_status.tr(),
                                    valueWidget: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        // Status badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0,
                                            vertical: 4.0,
                                          ),
                                          width: 12,
                                          decoration: BoxDecoration(
                                            color: badgeColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),

                                        // Status text
                                        Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                                start: 6,
                                              ),
                                          child: Text(
                                            badgeString,
                                            style: textTheme.titleSmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                    isDark: true,
                                  ),
                                  if ((purchase.supplier?.name.isNotEmpty ??
                                          false) ||
                                      (purchase
                                              .supplier
                                              ?.phoneNumber
                                              .isNotEmpty ??
                                          false)) ...<Widget>[
                                    SimpleTableRow(
                                      title: LocaleKeys.supplier_name.tr(),
                                      value: purchase.supplier?.name ?? '',
                                    ),
                                    SimpleTableRow(
                                      title: LocaleKeys.supplier_phone_number
                                          .tr(),
                                      valueWidget: InkWell(
                                        child: Text(
                                          purchase
                                                  .supplier
                                                  ?.fullPhoneNumber
                                                  .formatPhoneNumber ??
                                              '',
                                          textDirection: TextDirection.ltr,
                                          style: const TextStyle(
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                        onTap: () async {
                                          String phoneNumber =
                                              purchase
                                                  .supplier
                                                  ?.fullPhoneNumber ??
                                              '';
                                          if (phoneNumber.isNotEmpty) {
                                            // Analytics: call supplier
                                            _eventSender?.addEvent(
                                              AnalyticsEvent(
                                                _eventTags.itemClicked,
                                                properties: <String, dynamic>{
                                                  'item_name': 'supplier_phone',
                                                  'action': 'call',
                                                  'purchase_id': purchase.id,
                                                  'supplier_id':
                                                      purchase.supplier?.id,
                                                },
                                              ),
                                            );
                                            String url = 'tel:+$phoneNumber';
                                            if (await canLaunchUrlString(url)) {
                                              await launchUrlString(url);
                                            } else {}
                                          }
                                        },
                                      ),
                                      isDark: true,
                                    ),
                                  ],
                                  SimpleTableRow(
                                    title: LocaleKeys.supplier_invoice_number
                                        .tr(),
                                    value: purchase.sourceInvoiceId ?? '',
                                  ),
                                  SimpleTableRow(
                                    title: LocaleKeys.invoice_category.tr(),
                                    value: purchase.category?.tr(),
                                    isDark: true,
                                  ),
                                  SimpleTableRow(
                                    title: LocaleKeys.created_at.tr(),
                                    valueWidget: Flexible(
                                      child: Text(
                                        '${purchase.createdAt.formatDateWithRelativeInfoForDetails(dateFormat: dateFormat, languageCode: languageCode)} | ${purchase.createdAt.formatDateToTime(timeFormat: timeFormat)}',
                                        softWrap: true,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                  ),
                                  SimpleTableRow(
                                    title: LocaleKeys.bought_date.tr(),
                                    valueWidget: Flexible(
                                      child: Text(
                                        '${purchase.boughtAt.formatDateWithRelativeInfoForDetails(dateFormat: dateFormat, languageCode: languageCode)} | ${purchase.boughtAt.formatDateToTime(timeFormat: timeFormat)}',
                                        softWrap: true,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                    isDark: true,
                                  ),
                                ],
                              ),
                            ),

                            // 2. Payments
                            InfoCard(
                              bodyPadding: EdgeInsets.zero,
                              margin: cardPadding,
                              title: Text(
                                LocaleKeys.payments.tr(),
                                style: textTheme.titleMedium,
                              ),
                              body: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SimpleTableRow(
                                    title: LocaleKeys.payment_method.tr(),
                                    value: purchase.paymentMethod.name.tr(),
                                  ),
                                  if (isCashCredit || isCredit)
                                    SimpleTableRow(
                                      title: LocaleKeys.credit.tr(),
                                      valueWidget: MoneyText(
                                        currency: currency,
                                        value: purchase.totalPriceCredit,
                                      ),
                                      isDark: true,
                                    ),
                                  if (isCashCredit || isCash)
                                    SimpleTableRow(
                                      title: LocaleKeys.cash.tr(),
                                      valueWidget: MoneyText(
                                        currency: currency,
                                        value: purchase.totalPriceCash,
                                      ),
                                      isDark: !(isCredit || isCashCredit),
                                    ),
                                  if (purchase.discount > 0) ...<Widget>[
                                    SimpleTableRow(
                                      title: LocaleKeys.actual_price.tr(),
                                      valueWidget: MoneyText(
                                        currency: currency,
                                        value: purchase.actualPrice,
                                      ),
                                      isDark: isCashCredit,
                                    ),
                                    SimpleTableRow(
                                      title: LocaleKeys.discount.tr(),
                                      valueWidget: MoneyText(
                                        currency: currency,
                                        value: purchase.discount,
                                      ),
                                      isDark: !isCashCredit,
                                    ),
                                  ],
                                  SimpleTableRow(
                                    title: LocaleKeys.total.tr(),
                                    valueWidget: MoneyText(
                                      currency: currency,
                                      value: purchase.totalPrice,
                                    ),
                                    isDark: isCashCredit,
                                  ),
                                ],
                              ),
                            ),

                            // 3. Products
                            InfoCard(
                              margin: cardPadding,
                              title: Text(
                                LocaleKeys.products.tr(),
                                style: textTheme.titleMedium,
                              ),
                              body: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  for (final Product product
                                      in purchase.products)
                                    ProductCard(
                                      product: product,
                                      currency: currency,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Duplicate & Cancel button outline
                      // Shows if the purchase is active, or if the purchase is completed
                      // and the user has the delete-purchase permission.
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: Row(
                            spacing: 16,
                            children: <Widget>[
                              // Duplicate button
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    if (isFunctionActionAccessible()) {
                                      // Analytics: duplicate button tap
                                      _eventSender?.addEvent(
                                        AnalyticsEvent(
                                          _eventTags.itemClicked,
                                          properties: <String, dynamic>{
                                            'item_name': 'duplicate_invoice',
                                            'purchase_id': purchase.id,
                                          },
                                        ),
                                      );

                                      await context.appRouter.push(
                                        NewPurchaseRoute(
                                          purchase: purchase,
                                          onPurchaseAdded: (Purchase purchase) {
                                            _markPurchaseStale();
                                            widget.onPurchaseAdded?.call(
                                              purchase,
                                            );
                                          },
                                        ),
                                      );
                                    }
                                  },
                                  child: Text(
                                    LocaleKeys.duplicate.tr(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kWhiteColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                              // Cancel button
                              if (PermissionHelper.canCancelPurchase &&
                                  (purchase.status.isCompleted ||
                                      purchase.status.isActive))
                                Expanded(
                                  child: ElevatedButton(
                                    style: kRedElevatedOutlinedButtonTheme,
                                    onPressed: () async {
                                      if (isFunctionActionAccessible()) {
                                        // If the purchase is completed, ensure user has permission to delete
                                        if (purchase.status.isCompleted &&
                                            !PermissionHelper.checkPermissionWithDialog(
                                              context: context,
                                              permissionOrKey:
                                                  PermissionKey.cancelPurchase,
                                            )) {
                                          return;
                                        }
                                        // Analytics: cancel button tap
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.itemClicked,
                                            properties: <String, dynamic>{
                                              'item_name': 'cancel_invoice',
                                              'action': 'open_sheet',
                                              'purchase_id': purchase.id,
                                            },
                                          ),
                                        );
                                        bool isLoading = false;
                                        CustomBottomSheet.show(
                                          context,
                                          height: 350,
                                          title: LocaleKeys.cancel_this_invoice
                                              .tr(),
                                          widget: (BuildContext sheetContext) => Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              // Warning image.
                                              const Spacer(),
                                              const Center(
                                                child: Icon(
                                                  Icons.error_outline,
                                                  size: 80,
                                                  color: kOrangeColor,
                                                ),
                                              ),
                                              const Spacer(),

                                              // Title
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 30.0,
                                                    ),
                                                child: Text(
                                                  LocaleKeys
                                                      .are_you_sure_to_cancel_this_invoice
                                                      .tr(),
                                                  maxLines: 3,
                                                  style: textTheme.headlineSmall
                                                      ?.copyWith(
                                                        color: kBlackColor,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ),
                                              const Spacer(),

                                              StatefulBuilder(
                                                builder:
                                                    (
                                                      BuildContext sheetContext,
                                                      setState,
                                                    ) => Row(
                                                      children: <Widget>[
                                                        Expanded(
                                                          child: IndicatorButton(
                                                            text: LocaleKeys
                                                                .confirm
                                                                .tr(),
                                                            onLoadingText:
                                                                LocaleKeys
                                                                    .confirming
                                                                    .tr(),
                                                            isLoading:
                                                                isLoading,
                                                            onPressed: () async {
                                                              if (isLoading) {
                                                                return;
                                                              }
                                                              setState(
                                                                () =>
                                                                    isLoading =
                                                                        true,
                                                              );
                                                              // Analytics: confirm cancel
                                                              _eventSender?.addEvent(
                                                                AnalyticsEvent(
                                                                  _eventTags
                                                                      .itemClicked,
                                                                  properties:
                                                                      <
                                                                        String,
                                                                        dynamic
                                                                      >{
                                                                        'item_name':
                                                                            'cancel_invoice',
                                                                        'action':
                                                                            'confirm',
                                                                        'purchase_id':
                                                                            purchase.id,
                                                                      },
                                                                ),
                                                              );
                                                              try {
                                                                await purchasesRepository
                                                                    .cancelPurchase(
                                                                      purchase.id ??
                                                                          '',
                                                                    )
                                                                    .then(
                                                                      (
                                                                        Either<
                                                                          ApiException,
                                                                          void
                                                                        >
                                                                        value,
                                                                      ) => value.fold(
                                                                        (
                                                                          ApiException
                                                                          l,
                                                                        ) {
                                                                          setState(
                                                                            () =>
                                                                                isLoading = false,
                                                                          );
                                                                          CustomSnackBar.error(
                                                                            context,
                                                                            message:
                                                                                l.message,
                                                                          );
                                                                        },
                                                                        (
                                                                          r,
                                                                        ) async {
                                                                          final Purchase
                                                                          updatedPurchase = purchase.copyWith(
                                                                            status:
                                                                                ElementStatus.canceled,
                                                                          );

                                                                          context
                                                                              .read<
                                                                                PurchaseDetailsCubit
                                                                              >()
                                                                              .updatePurchase(
                                                                                updatedPurchase,
                                                                              );

                                                                          widget.onPurchaseUpdated?.call(
                                                                            updatedPurchase,
                                                                          );

                                                                          _markPurchaseStale();

                                                                          await sheetContext
                                                                              .appRouter
                                                                              .maybePop();

                                                                          CustomSnackBar.successful(
                                                                            context,
                                                                            message:
                                                                                LocaleKeys.invoice_canceled_successfully.tr(),
                                                                          );
                                                                        },
                                                                      ),
                                                                    );
                                                              } catch (e, s) {
                                                                logger.e(
                                                                  'Error while canceling reservation',
                                                                  error: e,
                                                                  stackTrace: s,
                                                                );
                                                                // Show snackbar with error message
                                                                CustomSnackBar.error(
                                                                  context,
                                                                  message:
                                                                      LocaleKeys
                                                                          .error_happened
                                                                          .tr(),
                                                                );
                                                              }
                                                            },
                                                          ),
                                                        ),
                                                        kHorizontalSpace,
                                                        Expanded(
                                                          child: ElevatedButton(
                                                            style:
                                                                kElevatedOutlinedButtonTheme,
                                                            child: Text(
                                                              LocaleKeys.cancel
                                                                  .tr(),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: kElevatedOutlinedButtonTheme
                                                                  .textStyle
                                                                  ?.resolve(
                                                                    WidgetState
                                                                        .values
                                                                        .toSet(),
                                                                  )
                                                                  ?.copyWith(
                                                                    color:
                                                                        kBlackColor,
                                                                  ),
                                                            ),
                                                            onPressed: () =>
                                                                sheetContext
                                                                    .appRouter
                                                                    .maybePop(),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                    },
                                    child: Text(
                                      LocaleKeys.cancel_this_invoice.tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kRedColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
