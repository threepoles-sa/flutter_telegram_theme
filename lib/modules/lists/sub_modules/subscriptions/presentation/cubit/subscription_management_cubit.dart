import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/coupon_validation_result.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/payment_verification_result.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_history_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_management_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'subscription_management_state.dart';

/// Cubit for managing subscription feature (Web only).
class SubscriptionManagementCubit extends Cubit<SubscriptionManagementState> {
  SubscriptionManagementCubit({SubscriptionManagementRepository? repository})
    : _repository =
          repository ??
          SubscriptionManagementRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            salonId: GetIt.I<AppServices>().salon?.id ?? '',
            userId: GetIt.I<AppServices>().user?.id ?? '',
          ),
      super(const SubscriptionManagementState());

  final SubscriptionManagementRepository _repository;

  /// Loads all initial data: plans, current subscription, and referral code.
  Future<void> loadInitialData() async {
    await Future.wait(<Future<void>>[
      loadSubscriptionPlans(),
      loadCurrentSubscription(),
      loadReferralCode(),
    ]);
  }

  /// Loads available subscription plans.
  Future<void> loadSubscriptionPlans() async {
    emit(state.copyWith(plansStatus: RequestStatus.loading));

    final Either<ApiException, List<SubscriptionPlan>> result =
        await _repository.getSubscriptionPlans(countryCode: 'SA');

    if (isClosed) return;

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            plansStatus: RequestStatus.failure,
            plansError: error.message,
          ),
        );
      },
      (List<SubscriptionPlan> plans) {
        emit(state.copyWith(plansStatus: RequestStatus.success, plans: plans));
      },
    );
  }

  /// Loads current subscription.
  Future<void> loadCurrentSubscription() async {
    emit(state.copyWith(currentSubscriptionStatus: RequestStatus.loading));

    final Either<ApiException, Subscription?> result = await _repository
        .getCurrentSubscription();

    if (isClosed) return;

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            currentSubscriptionStatus: RequestStatus.failure,
            currentSubscriptionError: error.message,
          ),
        );
      },
      (Subscription? subscription) {
        emit(
          state.copyWith(
            currentSubscriptionStatus: RequestStatus.success,
            currentSubscription: subscription,
            clearCurrentSubscription: subscription == null,
          ),
        );
      },
    );
  }

  /// Loads subscription history with pagination.
  Future<void> loadSubscriptionHistory({int page = 1, int perPage = 5}) async {
    emit(state.copyWith(historyStatus: RequestStatus.loading));

    final Either<ApiException, SubscriptionHistory> result = await _repository
        .getSubscriptionHistory(page: page, perPage: perPage);

    if (isClosed) return;

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            historyStatus: RequestStatus.failure,
            historyError: error.message,
          ),
        );
      },
      (SubscriptionHistory history) {
        emit(
          state.copyWith(
            historyStatus: RequestStatus.success,
            history: history,
          ),
        );
      },
    );
  }

  /// Loads referral code.
  Future<void> loadReferralCode() async {
    final Either<ApiException, String?> result = await _repository
        .getReferralCode();

    if (isClosed) return;

    result.fold((ApiException _) {}, (String? code) {
      emit(state.copyWith(referralCode: code));
    });
  }

  /// Selects a subscription plan directly (for checkout view).
  void selectPlanDirectly(SubscriptionPlan plan) {
    emit(
      state.copyWith(
        plans: <SubscriptionPlan>[...state.plans, plan],
        selectedPlanId: plan.id,
        clearAppliedCoupon: true,
        couponCode: '',
      ),
    );
  }

  /// Selects a subscription plan by ID.
  Future<void> selectPlanById(String planId) async {
    // If plans are already loaded, just select it.
    final SubscriptionPlan? plan = state.plans.firstWhereOrNull(
      (SubscriptionPlan p) => p.id == planId,
    );

    if (plan != null) {
      selectPlanDirectly(plan);
      return;
    }

    // Otherwise, load plans first.
    await loadSubscriptionPlans();
    final SubscriptionPlan? loadedPlan = state.plans.firstWhereOrNull(
      (SubscriptionPlan p) => p.id == planId,
    );

    if (loadedPlan != null) {
      selectPlanDirectly(loadedPlan);
    }
  }

  /// Toggles auto-renew setting.
  void toggleAutoRenew() {
    emit(state.copyWith(autoRenewEnabled: !state.autoRenewEnabled));
  }

  /// Updates coupon code input.
  void updateCouponCode(String code) {
    emit(state.copyWith(couponCode: code, clearAppliedCoupon: true));
  }

  /// Validates a coupon code.
  Future<void> validateCoupon() async {
    if (state.selectedPlanId == null || state.couponCode.isEmpty) return;

    emit(
      state.copyWith(
        couponStatus: RequestStatus.loading,
        clearCouponError: true,
      ),
    );

    final Either<ApiException, CouponValidationResult> result =
        await _repository.validateCoupon(
          planId: state.selectedPlanId!,
          couponCode: state.couponCode,
        );

    if (isClosed) return;

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            couponStatus: RequestStatus.failure,
            couponError: error.message,
            clearAppliedCoupon: true,
          ),
        );
      },
      (CouponValidationResult coupon) {
        emit(
          state.copyWith(
            couponStatus: coupon.isValid
                ? RequestStatus.success
                : RequestStatus.failure,
            couponError: coupon.isValid ? null : coupon.message,
            appliedCoupon: coupon.isValid ? coupon : null,
          ),
        );
      },
    );
  }

  /// Clears applied coupon.
  void clearCoupon() {
    emit(
      state.copyWith(
        clearAppliedCoupon: true,
        couponStatus: RequestStatus.initial,
        clearCouponError: true,
      ),
    );
  }

  /// Creates checkout and returns redirect URL.
  Future<String?> createCheckout() async {
    if (state.selectedPlanId == null) {
      return null;
    }

    emit(state.copyWith(checkoutStatus: RequestStatus.loading));

    final Either<ApiException, String> result = await _repository
        .createSubscriptionCheckout(
          planId: state.selectedPlanId!,
          autoRenew: state.autoRenewEnabled,
          couponCode: state.appliedCoupon != null ? state.couponCode : null,
          redirectEnv: kIsWeb ? Env.paymentRedirectEnv : null,
        );

    if (isClosed) return null;

    return result.fold(
      (ApiException error) {
        emit(state.copyWith(checkoutStatus: RequestStatus.failure));
        return null;
      },
      (String url) {
        emit(
          state.copyWith(
            checkoutStatus: RequestStatus.success,
            checkoutUrl: url,
          ),
        );
        return url;
      },
    );
  }

  /// Verifies payment after checkout callback.
  Future<PaymentVerificationResult?> verifyPayment(String transactionId) async {
    emit(state.copyWith(checkoutStatus: RequestStatus.loading));

    final Either<ApiException, PaymentVerificationResult> result =
        await _repository.verifyPaymentStatus(transactionId);
    if (isClosed) return null;

    return result.fold(
      (ApiException error) {
        if (error.statusCode == 404) {
          const PaymentVerificationResult notFoundResult =
              PaymentVerificationResult(success: false, isNotFound: true);
          emit(
            state.copyWith(
              checkoutStatus: RequestStatus.failure,
              verificationResult: notFoundResult,
            ),
          );
          return notFoundResult;
        }

        emit(state.copyWith(checkoutStatus: RequestStatus.failure));
        return null;
      },
      (PaymentVerificationResult verification) {
        if (verification.success) {
          emit(
            state.copyWith(
              checkoutStatus: RequestStatus.success,
              currentSubscription: verification.subscription,
              clearCheckoutUrl: true,
              clearSelectedPlanId: true,
              clearAppliedCoupon: true,
              verificationResult: verification,
            ),
          );
        } else {
          emit(
            state.copyWith(
              checkoutStatus: RequestStatus.failure,
              checkoutUrl: verification.retryUrl,
              verificationResult: verification,
            ),
          );
        }
        return verification;
      },
    );
  }

  /// Requests a refund.
  Future<bool> requestRefund(String subscriptionId, {String? reason}) async {
    emit(state.copyWith(refundStatus: RequestStatus.loading));

    final Either<ApiException, void> result = await _repository.requestRefund(
      subscriptionId: subscriptionId,
      reason: reason,
    );

    if (isClosed) return false;

    return result.fold(
      (ApiException error) {
        emit(state.copyWith(refundStatus: RequestStatus.failure));
        return false;
      },
      (_) {
        emit(state.copyWith(refundStatus: RequestStatus.success));
        loadCurrentSubscription();
        loadSubscriptionHistory(page: state.history?.page ?? 1);
        return true;
      },
    );
  }

  /// Downloads invoice bytes for a subscription.
  /// Returns a record with bytes (if successful) and error message (if failed).
  Future<({Uint8List? bytes, String? errorMessage})> downloadInvoice(
    String subscriptionId,
  ) async {


    emit(
      state.copyWith(
        invoiceDownloadStatus: RequestStatus.loading,
        downloadingSubscriptionId: subscriptionId,
      ),
    );



    final Either<ApiException, Uint8List> result = await _repository
        .downloadInvoiceByBytes(subscriptionId);



    if (isClosed) {

      return (bytes: null, errorMessage: null);
    }

    return result.fold(
      (ApiException error) {

        emit(
          state.copyWith(
            invoiceDownloadStatus: RequestStatus.failure,
            clearDownloadingSubscriptionId: true,
          ),
        );
        return (bytes: null, errorMessage: error.message);
      },
      (Uint8List bytes) {

        emit(
          state.copyWith(
            invoiceDownloadStatus: RequestStatus.success,
            clearDownloadingSubscriptionId: true,
          ),
        );
        return (bytes: bytes, errorMessage: null);
      },
    );
  }

  /// Retries all loading operations.
  void retryAllLoading() {
    loadInitialData();
    loadSubscriptionHistory();
  }
}
