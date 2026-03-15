import 'dart:convert';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/coupon_validation_result.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/payment_verification_result.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_history_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';

/// Repository for subscription management features (Web only).
/// This is separate from the existing SubscriptionRepository which handles
/// mobile auth flow for external website redirect.
class SubscriptionManagementRepository extends AbstractRepository {
  SubscriptionManagementRepository({
    required super.apiBaseHelper,
    super.salonId,
    super.userId,
  });

  /// Fetches available subscription plans for a country.
  Future<Either<ApiException, List<SubscriptionPlan>>> getSubscriptionPlans({
    String countryCode = 'SA',
  }) async {
    const String endpoint = Endpoints.subscriptionPlans;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
        queryParameters: <String, dynamic>{'country_code': countryCode},
      );

      final List<dynamic> dataList =
          response.data?['data'] as List<dynamic>? ?? <dynamic>[];
      final List<SubscriptionPlan> plans = dataList
          .map(
            (item) => SubscriptionPlan.fromJson(item as Map<String, dynamic>),
          )
          .toList();

      return Right<ApiException, List<SubscriptionPlan>>(plans);
    } on ApiException catch (error) {
      return Left<ApiException, List<SubscriptionPlan>>(error);
    } catch (error) {
      return Left<ApiException, List<SubscriptionPlan>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Gets the current active subscription.
  Future<Either<ApiException, Subscription?>> getCurrentSubscription({
    String? salonId,
  }) async {
    const String endpoint = Endpoints.salonSubscriptionsCurrent;
    final EnvManagementService envManagementService =
        EnvManagementService.instance;

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
        headers: <String, String>{if (salonId != null) 'X-Salon-ID': salonId},
      );

      final dynamic data = response.data?['data'] ?? response.data;
      if (data == null) {
        return const Right<ApiException, Subscription?>(null);
      }

      return Right<ApiException, Subscription?>(
        envManagementService.applyCurrentSubscription(
          Subscription.fromJson(data as Map<String, dynamic>),
        ),
      );
    } on ApiException catch (error) {
      if (error.statusCode == 404) {
        return const Right<ApiException, Subscription?>(null);
      }
      return Left<ApiException, Subscription?>(error);
    } catch (error) {
      return Left<ApiException, Subscription?>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Gets subscription history with pagination.
  Future<Either<ApiException, SubscriptionHistory>> getSubscriptionHistory({
    int page = 1,
    int perPage = 5,
    String? salonId,
  }) async {
    const String endpoint = Endpoints.salonSubscriptions;
    final EnvManagementService envManagementService =
        EnvManagementService.instance;

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
        headers: <String, String>{if (salonId != null) 'X-Salon-ID': salonId},
        queryParameters: <String, dynamic>{
          'page': page,
          'perPage': perPage,
          'per_page': perPage,
        },
      );

      return Right<ApiException, SubscriptionHistory>(
        envManagementService.applySubscriptionHistory(
          SubscriptionHistory.fromJson(response.data ?? <String, dynamic>{}),
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, SubscriptionHistory>(error);
    } catch (error) {
      return Left<ApiException, SubscriptionHistory>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Creates a subscription checkout and returns the redirect URL.
  Future<Either<ApiException, String>> createSubscriptionCheckout({
    required String planId,
    bool autoRenew = true,
    String? couponCode,
    String? redirectEnv,
  }) async {
    const String endpoint = Endpoints.salonSubscriptionsPay;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'plan_id': planId,
          'auto_renew': autoRenew ? 1 : 0,
          if (couponCode != null && couponCode.isNotEmpty) 'coupon': couponCode,
          if (redirectEnv != null) 'return_url': redirectEnv,
        },
      );

      // Try multiple paths for the redirect URL
      final Map<String, dynamic>? data = response.data;
      final Map<String, dynamic>? innerData =
          data?['data'] is Map<String, dynamic>
          ? data!['data'] as Map<String, dynamic>
          : null;
      final Map<String, dynamic>? transaction =
          data?['transaction'] is Map<String, dynamic>
          ? data!['transaction'] as Map<String, dynamic>
          : innerData?['transaction'] is Map<String, dynamic>
          ? innerData!['transaction'] as Map<String, dynamic>
          : null;

      // Check various paths where the URL might be
      final String? redirectUrl =
          transaction?['url']?.toString() ??
          data?['redirect_url']?.toString() ??
          innerData?['redirect_url']?.toString() ??
          data?['url']?.toString() ??
          innerData?['url']?.toString();

      if (redirectUrl == null || redirectUrl.isEmpty) {
        return Left<ApiException, String>(
          UnknownException(
            message: LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }

      return Right<ApiException, String>(redirectUrl);
    } on ApiException catch (error) {
      return Left<ApiException, String>(error);
    } catch (error) {
      return Left<ApiException, String>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Verifies payment status after checkout callback.
  Future<Either<ApiException, PaymentVerificationResult>> verifyPaymentStatus(
    String transactionId,
  ) async {
    const String endpoint = Endpoints.paymentTransactionStatus;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
        queryParameters: <String, dynamic>{
          'gateway_transaction_id': transactionId,
        },
      );

      return Right<ApiException, PaymentVerificationResult>(
        PaymentVerificationResult.fromJson(
          response.data ?? <String, dynamic>{},
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, PaymentVerificationResult>(error);
    } catch (error) {
      return Left<ApiException, PaymentVerificationResult>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Validates a coupon code.
  Future<Either<ApiException, CouponValidationResult>> validateCoupon({
    required String planId,
    required String couponCode,
  }) async {
    const String endpoint = Endpoints.salonSubscriptionsCouponsValidate;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{'plan_id': planId, 'coupon': couponCode.trim()},
      );

      return Right<ApiException, CouponValidationResult>(
        CouponValidationResult.fromJson(response.data ?? <String, dynamic>{}),
      );
    } on ApiException catch (error) {
      return Left<ApiException, CouponValidationResult>(error);
    } catch (error) {
      return Left<ApiException, CouponValidationResult>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Returns the invoice endpoint path for a subscription.
  /// The caller should construct the full URL and open in browser.
  String getInvoiceEndpoint(String subscriptionId) =>
      Endpoints.salonSubscriptionsInvoice(subscriptionId);

  /// Downloads the invoice bytes for a subscription.
  Future<Either<ApiException, Uint8List>> downloadInvoiceByBytes(
    String subscriptionId,
  ) async {
    final String endpoint = getInvoiceEndpoint(subscriptionId);

    try {
      final Response<Uint8List> response = await apiBaseHelper.dio
          .get<Uint8List>(
            endpoint,
            options: Options(responseType: ResponseType.bytes),
          );

      final Uint8List? bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        return Left<ApiException, Uint8List>(
          UnknownException(
            message: LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }

      return Right<ApiException, Uint8List>(bytes);
    } on DioException catch (dioError) {
      // Parse the response body to extract the backend error message
      String errorMessage = dioError.message ?? dioError.toString();
      final dynamic responseData = dioError.response?.data;

      if (responseData is Uint8List) {
        try {
          final String jsonString = String.fromCharCodes(responseData);

          final Map<String, dynamic> jsonData =
              json.decode(jsonString) as Map<String, dynamic>;
          if (jsonData.containsKey('message') && jsonData['message'] != null) {
            errorMessage = jsonData['message'].toString();
          }
        } catch (e) {}
      } else if (responseData is Map<String, dynamic>) {
        if (responseData.containsKey('message') &&
            responseData['message'] != null) {
          errorMessage = responseData['message'].toString();
        }
      }

      return Left<ApiException, Uint8List>(
        UnknownException(message: errorMessage, url: endpoint),
      );
    } catch (error) {
      return Left<ApiException, Uint8List>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Requests a refund for a subscription.
  Future<Either<ApiException, void>> requestRefund({
    required String subscriptionId,
    String? reason,
  }) async {
    const String endpoint = Endpoints.salonSubscriptionsRefund;
    try {
      await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'salon_subscription_id': subscriptionId,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Gets the user's referral code.
  Future<Either<ApiException, String?>> getReferralCode() async {
    const String endpoint = Endpoints.referralCodes;
    try {
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      final dynamic data = response.data;

      // Handle multiple possible response shapes
      if (data is String) {
        return Right<ApiException, String?>(data);
      } else if (data is List && data.isNotEmpty) {
        final dynamic first = data[0];
        if (first is String) {
          return Right<ApiException, String?>(first);
        }
        if (first is Map<String, dynamic>) {
          return Right<ApiException, String?>(
            first['code']?.toString() ??
                first['referralCode']?.toString() ??
                first['referral_code']?.toString(),
          );
        }
      } else if (data is Map<String, dynamic>) {
        final dynamic innerData = data['data'];
        if (innerData is String) {
          return Right<ApiException, String?>(innerData);
        }
        if (innerData is Map<String, dynamic>) {
          return Right<ApiException, String?>(
            innerData['code']?.toString() ??
                innerData['referralCode']?.toString() ??
                innerData['referral_code']?.toString() ??
                innerData['attributes']?['code']?.toString() ??
                innerData['attributes']?['referral_code']?.toString(),
          );
        }
        return Right<ApiException, String?>(
          data['code']?.toString() ??
              data['referralCode']?.toString() ??
              data['referral_code']?.toString(),
        );
      }

      return const Right<ApiException, String?>(null);
    } on ApiException catch (error) {
      return Left<ApiException, String?>(error);
    } catch (error) {
      return Left<ApiException, String?>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Is trial available for the user?
  Future<Either<ApiException, bool>> isTrialAvailable({String? salonId}) async {
    const String endpoint = Endpoints.trail;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
        headers: <String, String>{if (salonId != null) 'X-Salon-ID': salonId},
      );

      final bool isAvailable =
          response.data?['can_get_trial'] as bool? ?? false;

      return Right<ApiException, bool>(isAvailable);
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Requests a trial subscription for the user.
  Future<Either<ApiException, void>> requestTrial() async {
    const String endpoint = Endpoints.trail;
    try {
      await apiBaseHelper.post(endpoint: endpoint);

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }
}
