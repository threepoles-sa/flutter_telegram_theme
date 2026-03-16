import 'package:salon_template/global.dart';

/// [Endpoints] is a class that contains all the endpoints of the backend API.
final class Endpoints {
  Endpoints._();

  static const String orders = '/orders';
  static String invoice(String reservationId) =>
      '$orders/$reservationId/invoices';
  static const String services = '/services';
  static const String packages = '/packages';
  static const String packageServices = '/package_services';
  static const String stageSettings = '/stage_settings';
  static const String serviceTypes = '/service_types';
  static const String specialists = '/specialists';
  static const String purchases = '/purchases';
  static const String product = '/product';
  static const String suppliers = '/suppliers';
  static const String purchasesCategories = '/purchases_categories';
  static const String salons = '/salons';
  static const String organizations = '/organizations';
  static String organizationSalons(String organizationId) =>
      '$organizations/$organizationId$salons';
  static String approveSalonRequest(String salonId) =>
      '$salons/$salonId/approve';
  static const String deactivateSalon = '$salons/deactivate';
  static const String salonPath = '$salons/urls';
  static const String salonPathCheck = '$salons/path/check';
  static const String salonAttributes = '$salons/attributes';
  static const String salonAttributesImages = '$salons/attributes/images';

  static const String customers = '/salons/customers';
  static const String contract = '/salon_contracts';
  static const String salonContracts = '/salonContracts';
  static const String deactivateContract = '$salonContracts/deactivate';
  static const String incentive = '/bouns';
  static const String bonuses = '/bonuses';
  static const String users = '/users';
  static const String filteredUsers = '$users/filtered';
  static const String upgradeUser = '$users/upgrade';
  static const String availableRoles = '/roles';
  static const String subscriptionDiscount = '/subscription_discount';
  static const String storage = '/storage';
  static const String shifts = '/shifts';

  static const String updatePhoneNumber = '$users/mobileNumbers/update';
  static const String verifyNewPhoneNumber = '$users/mobileNumbers/verify';
  static const String subscriptionPlans = '/subscriptionPlans';

  // Subscription Management Endpoints (Web)
  static const String salonSubscriptions = '/salonSubscriptions';
  static const String salonSubscriptionsCurrent = '$salonSubscriptions/current';
  static const String salonSubscriptionsPay = '$salonSubscriptions/pay';
  static const String salonSubscriptionsRefund = '$salonSubscriptions/refund';
  static const String salonSubscriptionsCouponsValidate =
      '$salonSubscriptions/coupons/validate';
  static String salonSubscriptionsInvoice(String subscriptionId) =>
      '$salonSubscriptions/$subscriptionId/invoices';
  static const String paymentTransactionStatus =
      '/payments/transactions/status';

  // POS Endpoints
  // static const String registerPosDevice = '/nearpay/devices';
  static const String posDevices = '/nearpay/devices';
  static const String posOrder = '/nearpay/orders';
  static const String checkCurrentActiveDevice = '/nearpay/devices/check';
  static const String posProfile = '/nearpay/settings';

  static const String authentication = '/auth';
  static String get sendRegistrationOtp => flavor.isProduction
      ? '$authentication/register/send'
      : '$authentication/register/send/dev';
  static String get verifyRegistrationOtp => flavor.isProduction
      ? '$authentication/register/verify'
      : '$authentication/register/verify/dev';
  static String get sendUpdatePasswordRequest => flavor.isProduction
      ? '/users/passwords/update'
      : '/users/passwords/update/dev';
  static String get verifyUpdatePassword => flavor.isProduction
      ? '/users/passwords/verify'
      : '/users/passwords/verify/dev';
  static String get sendOtp =>
      flavor.isProduction ? '$authentication/send' : '$authentication/send/dev';
  static String get verifyOtp => flavor.isProduction
      ? '$authentication/verify'
      : '$authentication/verify/dev';
  static const String resendOtp = '$authentication/resend';
  static const String register = '$authentication/register';
  static const String registerDevice = '$register/device';
  static const String me = '$authentication/me';
  static const String meUser = '$authentication/me/user';
  static const String refreshToken = '$authentication/refresh';
  static const String checkPassword = '$authentication/checkPassword';
  static const String subscription = '$authentication/subscription';

  // Web Authentication Endpoints
  static String get webAuthSendOtp => flavor.isProduction
      ? '$authentication/web-auth/send'
      : '$authentication/web-auth/send/dev';
  static String get webAuthVerifyOtp => flavor.isProduction
      ? '$authentication/web-auth/verify'
      : '$authentication/web-auth/verify/dev';
  static String get webAuthLogin => flavor.isProduction
      ? '$authentication/web-auth/login'
      : '$authentication/web-auth/login/dev';

  static const String settings = '/Settings';
  static const String logout = '$authentication/logout';
  static const String completeAccount = '$authentication/register/complete';

  static const String financialReport = '/financialReports';
  static const String financialSummary = '$financialReport/salonSummary';
  static const String customerPlatformStatistics =
      '$financialReport/customerPlatform';
  static const String generalReport =
      '$financialReport/generalReports/financialManagement';
  static const String generalPurchasesReport =
      '$financialReport/generalReports/purchases/summary';
  static const String purchasesBarChartData =
      '$financialReport/purchases/charts';
  static const String usersPurchases = '$financialReport/purchases/users';
  static const String revenueBarChartData =
      '$financialReport/financialManagement/charts';
  static const String usersGeneralReports =
      '$financialReport/financialManagement/topSpecialists';
  static const String usersSalonOrdersTotals =
      '$financialReport/financialManagement/usersSalonOrdersTotals';
  static String campaignStats(String campaignId) =>
      '/salons/campaigns/$campaignId/statistics';
  static const String campaign = '/salons/campaigns';

  // Location endpoints
  static const String cities = '/cities';
  static const String neighborhoods = '/districts';

  static const String termsPage = '/sections/pages/terms';
  static const String whatsNew = '/sections/pages/whats_new';
  static const String helpCenterPage = 'help_center_page';

  static const String referralCodes = '/referralCodes';
  static const String trail = '/trial';
  static const String siteStatistics = customerPlatformStatistics;
}
