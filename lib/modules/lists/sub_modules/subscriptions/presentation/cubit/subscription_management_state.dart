part of 'subscription_management_cubit.dart';

/// State for subscription management feature.
class SubscriptionManagementState extends Equatable {
  const SubscriptionManagementState({
    this.plansStatus = RequestStatus.initial,
    this.currentSubscriptionStatus = RequestStatus.initial,
    this.historyStatus = RequestStatus.initial,
    this.checkoutStatus = RequestStatus.initial,
    this.couponStatus = RequestStatus.initial,
    this.refundStatus = RequestStatus.initial,
    this.invoiceDownloadStatus = RequestStatus.initial,
    this.plans = const <SubscriptionPlan>[],
    this.currentSubscription,
    this.history,
    this.appliedCoupon,
    this.selectedPlanId,
    this.checkoutUrl,
    this.referralCode,
    this.plansError,
    this.currentSubscriptionError,
    this.historyError,
    this.autoRenewEnabled = true,
    this.couponCode = '',
    this.downloadingSubscriptionId,
    this.couponError,
    this.verificationResult,
  });

  final RequestStatus plansStatus;
  final RequestStatus currentSubscriptionStatus;
  final RequestStatus historyStatus;
  final RequestStatus checkoutStatus;
  final RequestStatus couponStatus;
  final RequestStatus refundStatus;
  final RequestStatus invoiceDownloadStatus;

  final List<SubscriptionPlan> plans;
  final Subscription? currentSubscription;
  final SubscriptionHistory? history;
  final CouponValidationResult? appliedCoupon;
  final String? selectedPlanId;
  final String? checkoutUrl;
  final String? referralCode;
  final String? plansError;
  final String? currentSubscriptionError;
  final String? historyError;
  final bool autoRenewEnabled;
  final String couponCode;
  final String? downloadingSubscriptionId;
  final String? couponError;
  final PaymentVerificationResult? verificationResult;

  /// Alias for autoRenewEnabled for cleaner API.
  bool get autoRenew => autoRenewEnabled;

  SubscriptionPlan? get selectedPlan => plans.firstWhereOrNull(
    (SubscriptionPlan plan) => plan.id == selectedPlanId,
  );

  bool get hasActiveSubscription =>
      currentSubscription?.status.isActive ?? false;

  bool get isLoading =>
      plansStatus.isLoading ||
      currentSubscriptionStatus.isLoading ||
      historyStatus.isLoading;

  bool get isInitialLoading =>
      (plans.isEmpty &&
          (plansStatus.isLoading || plansStatus == RequestStatus.initial)) ||
      (currentSubscription == null &&
          (currentSubscriptionStatus.isLoading ||
              currentSubscriptionStatus == RequestStatus.initial)) ||
      (history == null &&
          (historyStatus.isLoading || historyStatus == RequestStatus.initial));

  bool get allLoadingComplete =>
      !plansStatus.isLoading &&
      !currentSubscriptionStatus.isLoading &&
      !historyStatus.isLoading;

  bool get allFailed =>
      plansStatus.isFailure &&
      currentSubscriptionStatus.isFailure &&
      historyStatus.isFailure;

  SubscriptionManagementState copyWith({
    RequestStatus? plansStatus,
    RequestStatus? currentSubscriptionStatus,
    RequestStatus? historyStatus,
    RequestStatus? checkoutStatus,
    RequestStatus? couponStatus,
    RequestStatus? refundStatus,
    RequestStatus? invoiceDownloadStatus,
    List<SubscriptionPlan>? plans,
    Subscription? currentSubscription,
    bool clearCurrentSubscription = false,
    SubscriptionHistory? history,
    CouponValidationResult? appliedCoupon,
    bool clearAppliedCoupon = false,
    String? selectedPlanId,
    bool clearSelectedPlanId = false,
    String? checkoutUrl,
    bool clearCheckoutUrl = false,
    String? referralCode,
    String? plansError,
    bool clearPlansError = false,
    String? currentSubscriptionError,
    bool clearCurrentSubscriptionError = false,
    String? historyError,
    bool clearHistoryError = false,
    bool? autoRenewEnabled,
    String? couponCode,
    String? downloadingSubscriptionId,
    bool clearDownloadingSubscriptionId = false,
    String? couponError,
    bool clearCouponError = false,
    PaymentVerificationResult? verificationResult,
    bool clearVerificationResult = false,
  }) => SubscriptionManagementState(
    plansStatus: plansStatus ?? this.plansStatus,
    currentSubscriptionStatus:
        currentSubscriptionStatus ?? this.currentSubscriptionStatus,
    historyStatus: historyStatus ?? this.historyStatus,
    checkoutStatus: checkoutStatus ?? this.checkoutStatus,
    couponStatus: couponStatus ?? this.couponStatus,
    refundStatus: refundStatus ?? this.refundStatus,
    invoiceDownloadStatus: invoiceDownloadStatus ?? this.invoiceDownloadStatus,
    plans: plans ?? this.plans,
    currentSubscription: clearCurrentSubscription
        ? null
        : (currentSubscription ?? this.currentSubscription),
    history: history ?? this.history,
    appliedCoupon: clearAppliedCoupon
        ? null
        : (appliedCoupon ?? this.appliedCoupon),
    selectedPlanId: clearSelectedPlanId
        ? null
        : (selectedPlanId ?? this.selectedPlanId),
    checkoutUrl: clearCheckoutUrl ? null : (checkoutUrl ?? this.checkoutUrl),
    referralCode: referralCode ?? this.referralCode,
    plansError: clearPlansError ? null : (plansError ?? this.plansError),
    currentSubscriptionError: clearCurrentSubscriptionError
        ? null
        : (currentSubscriptionError ?? this.currentSubscriptionError),
    historyError: clearHistoryError
        ? null
        : (historyError ?? this.historyError),
    autoRenewEnabled: autoRenewEnabled ?? this.autoRenewEnabled,
    couponCode: couponCode ?? this.couponCode,
    downloadingSubscriptionId: clearDownloadingSubscriptionId
        ? null
        : (downloadingSubscriptionId ?? this.downloadingSubscriptionId),
    couponError: clearCouponError ? null : (couponError ?? this.couponError),
    verificationResult: clearVerificationResult
        ? null
        : (verificationResult ?? this.verificationResult),
  );

  @override
  List<Object?> get props => <Object?>[
    plansStatus,
    currentSubscriptionStatus,
    historyStatus,
    checkoutStatus,
    couponStatus,
    refundStatus,
    invoiceDownloadStatus,
    plans,
    currentSubscription,
    history,
    appliedCoupon,
    selectedPlanId,
    checkoutUrl,
    referralCode,
    plansError,
    currentSubscriptionError,
    historyError,
    autoRenewEnabled,
    couponCode,
    downloadingSubscriptionId,
    couponError,
    verificationResult,
  ];
}
