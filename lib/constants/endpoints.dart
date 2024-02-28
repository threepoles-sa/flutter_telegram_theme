/// [Endpoints] is a class that contains all the endpoints of the backend API.
final class Endpoints {
  Endpoints._();

  static const String reservations = '/reservations';
  static const String services = '/services';
  static const String servicesPackage = '/services_package';
  static const String servicesGroup = '/services_group';
  static const String stageSettings = '/stage_settings';
  static const String serviceTypes = '/service_types';
  static const String specialists = '/specialists';
  static const String purchases = '/purchases';
  static const String suppliers = '/suppliers';
  static const String purchasesCategories = '/purchases_categories';
  static const String salons = '/salons';
  static const String clients = '/clients';
  static const String contract = '/contract';
  static const String incentive = '/incentive';
  static const String users = '/users';
  static const String subscription = '/subscription';
  static const String subscriptionDiscount = '/subscription_discount';
  static const String storage = '/storage';

  static const String authentication = '/auth';
  static const String workingHours = '$salons/workingHours';
  static const String sendOtp = '$authentication/send';
  static const String verifyOtp = '$authentication/verify';
  static const String resendOtp = '$authentication/resend';
  static const String register = '$authentication/register';
  static const String me = '$authentication/me';
}
