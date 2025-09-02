import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/rsa_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/services/tap_payment_service.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';

class SubscriptionRepository extends AbstractRepository {
  final TapPaymentService _paymentService;
  SubscriptionRepository({
    required super.apiBaseHelper,
    required TapPaymentService paymentService,
    super.salonId,
    super.userId,
  }) : _paymentService = paymentService;

  /// Get all subscriptions history.
  Future<Either<ApiException, List<SubscriptionModel>>>
      getSubscriptionsHistory() async {
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      final List<SubscriptionModel> subscriptions = <SubscriptionModel>[
        SubscriptionModel(
          id: '1',
          price: 299,
          months: 3,
          startDate: DateTime.now().subtract(const Duration(days: 210)),
          endDate: DateTime.now().subtract(const Duration(days: 150)),
          mostPopular: false,
          savePercent: 0,
          status: SubscriptionStatus.canceled,
          currency: 'SAR',
        ),
        SubscriptionModel(
          id: '2',
          price: 599,
          months: 6,
          startDate: DateTime.now().subtract(const Duration(days: 150)),
          endDate: DateTime.now().subtract(const Duration(days: 90)),
          mostPopular: false,
          savePercent: 15,
          status: SubscriptionStatus.expired,
          currency: 'SAR',
        ),
        SubscriptionModel(
          id: '3',
          price: 999,
          months: 12,
          startDate: DateTime.now().subtract(const Duration(days: 90)),
          endDate: DateTime.now().subtract(const Duration(days: 30)),
          mostPopular: true,
          savePercent: 30,
          status: SubscriptionStatus.expired,
          currency: 'SAR',
        ),
        SubscriptionModel(
          id: '3',
          price: 999,
          months: 12,
          startDate: DateTime.now().subtract(const Duration(days: 30)),
          endDate: DateTime.now().add(const Duration(days: 30)),
          mostPopular: true,
          savePercent: 30,
          status: SubscriptionStatus.active,
          currency: 'SAR',
        ),
      ].reversed.toList();
      return Right<ApiException, List<SubscriptionModel>>(subscriptions);
    } on ApiException catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(error);
    } catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  Future<Either<ApiException, List<SubscriptionModel>>>
      getAvailablePlans() async {
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      final List<SubscriptionModel> plans = <SubscriptionModel>[
        SubscriptionModel(
          id: 'plan_1',
          price: 299,
          months: 3,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          mostPopular: false,
          savePercent: 0,
          status: SubscriptionStatus.active,
          currency: 'EGP',
        ),
        SubscriptionModel(
          id: 'plan_2',
          price: 599,
          months: 6,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          mostPopular: false,
          savePercent: 15,
          status: SubscriptionStatus.active,
          currency: 'USD',
        ),
        SubscriptionModel(
          id: 'plan_3',
          price: 999,
          months: 12,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          mostPopular: true,
          savePercent: 30,
          status: SubscriptionStatus.active,
          currency: 'SAR',
        ),
      ];
      return Right<ApiException, List<SubscriptionModel>>(plans);
    } catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  Future<void> subscribe({
    required SubscriptionModel subscription,
    required Function(String success) onSuccess,
    required Function(String error) onError,
    required Function() onClose,
    required Function() onReady,
    required Function() onCancel,
  }) async {
    try {
      final String endpoint = '/subscribe';
      // Step 1: Generate fresh RSA keys
      final RsaKeyPair keyPair = RsaHelper.generate();

      // Step 2: Encrypt password with device's public key
      final String encryptedPassword = 'hhhh';

      // Step 3: Get PEM public key
      final String publicKeyPem = keyPair.encodePublicKeyToPem();

      // Step 4: Send request to backend using API helper
      // final Response<dynamic> response = await apiBaseHelper.post(
      //   endpoint: endpoint,
      //   body: <String, String>{
      //     'public_key': publicKeyPem,
      //     'encrypted_password': encryptedPassword,
      //     'subscription_id': subscription.id,
      //   },
      // );

      if (true) {
        // final dynamic encryptedJson =
        //     jsonDecode(response.data)['encrypted_checkout_json'];
        // final dynamic encryptedPublicKey =
        //     jsonDecode(response.data)['encrypted_public_key'];
        // final dynamic encryptedSecretKey =
        //     jsonDecode(response.data)['encrypted_secret_key'];

        // Step 5: Decrypt
        // final String decryptedJson = keyPair.decrypt(encryptedJson);
        // final String decryptedPublicKey = keyPair.decrypt(encryptedPublicKey);
        // final String decryptedSecretKey = keyPair.decrypt(encryptedSecretKey);

        // final Map<String, dynamic> checkoutConfig =
        //     jsonDecode(decryptedJson) as Map<String, dynamic>;

        // Step 6: Generate Tap hash using payment service
        final String hash = _paymentService.generateTapHash(
          publicKey: 'pk_test_EtHFV4BuPQokJT6jiROls87Y',
          secretKey: 'sk_test_XKokBfNWv6FIYuTMg5sLPjhJ',
          amount: subscription.price,
          currency: subscription.currency,
        );
        Map<String, dynamic> configurations = <String, dynamic>{
          'hashString': hash,
          'language': 'en',
          'themeMode': 'light',
          'supportedPaymentMethods': 'ALL',
          'paymentType': 'ALL',
          'selectedCurrency': subscription.currency,
          'supportedCurrencies': 'ALL',
          'supportedPaymentTypes': <dynamic>[],
          'supportedRegions': <dynamic>[],
          'supportedSchemes': <dynamic>[],
          'supportedCountries': <dynamic>[],
          'gateway': <String, String>{
            'publicKey': 'pk_test_EtHFV4BuPQokJT6jiROls87Y',
            'merchantId': '599424',
          },
          'customer': <String, Object>{
            'firstName': 'Android',
            'lastName': 'Test',
            'email': 'example@gmail.com',
            'phone': <String, String>{
              'countryCode': '965',
              'number': '55567890'
            },
          },
          'transaction': <String, Object>{
            'mode': 'charge',
            'charge': <String, Object>{
              'saveCard': true,
              'auto': <String, Object>{'type': 'VOID', 'time': 100},
              'redirect': <String, String>{
                'url': 'https://demo.staging.tap.company/v2/sdk/checkout',
              },
              'threeDSecure': true,
            },
          },
          'amount': subscription.price.toStringAsFixed(2),
          'order': <String, Object>{
            'id': '',
            'currency': subscription.currency,
            'amount': subscription.price.toStringAsFixed(2),
            'items': <Map<String, Object>>[
              <String, Object>{
                'amount': subscription.price.toStringAsFixed(2),
                'currency': subscription.currency,
                'name': 'Item Title 1',
                'quantity': 1,
                'description': 'item description 1',
              },
            ],
          },
          'cardOptions': <String, Object>{
            'showBrands': true,
            'showLoadingState': false,
            'collectHolderName': true,
            'preLoadCardName': '',
            'cardNameEditable': true,
            'cardFundingSource': 'all',
            'saveCardOption': 'all',
            'forceLtr': false,
            'alternativeCardInputs': <String, bool>{
              'cardScanner': true,
              'cardNFC': true
            },
          },
          'isApplePayAvailableOnClient': true,
        };
        // checkoutConfig['hashString'] = hash;

        // checkoutConfig['save_card'] = true;

        configurations['cardOptions']['alternativeCardInputs']['cardScanner'] = await AppPermissionHelper.isPermissionGranted(AppPermission.camera);

        await _paymentService.startCheckoutWithConfig(
          checkoutConfig: configurations,
          onSuccess: onSuccess,
          onError: onError,
          onClose: onClose,
          onReady: onReady,
          onCancel: onCancel,
        );
      } else {
        // onError('${LocaleKeys.error_happened.tr()}: ${response.statusMessage}');
      }
    } catch (e) {
      onError('${LocaleKeys.error_happened.tr()}: ${e.toString()}');
    }
  }
}
