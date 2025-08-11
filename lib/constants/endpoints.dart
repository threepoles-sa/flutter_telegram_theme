/// [Endpoints] is a class that contains all the endpoints of the backend API.
final class Endpoints {
  Endpoints._();

  static const String orders = '/orders';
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
  static const String deactivateSalon = '$salons/deactivate';

  static const String customers = '/customers';
  static const String contract = '/salon_contracts';
  static const String salonContracts = '/salonContracts';
  static const String deactivateContract = '$salonContracts/deactivate';
  static const String incentive = '/bouns';
  static const String bonuses = '/bonuses';
  static const String users = '/users';
  static const String filteredUsers = '$users/filtered';
  static const String upgradeUser = '$users/upgrade';
  static const String subscriptionDiscount = '/subscription_discount';
  static const String storage = '/storage';
  static const String workingHours = '$salons/workingHours';
  static const String updatePhoneNumber = '$users/mobileNumbers/update';
  static const String verifyNewPhoneNumber = '$users/mobileNumbers/verify';

  static const String authentication = '/auth';
  static const String sendRegistrationOtp = '$authentication/register/send';
  static const String verifyRegistrationOtp = '$authentication/register/verify';
  static const String sendOtp = '$authentication/send';
  static const String verifyOtp = '$authentication/verify';
  static const String resendOtp = '$authentication/resend';
  static const String register = '$authentication/register';
  static const String registerDevice = '$register/device';
  static const String me = '$authentication/me';
  static const String refreshToken = '$authentication/refresh';
  static const String checkPassword = '$authentication/checkPassword';
  static const String subscription = '$authentication/subscription';
  static const String settings = '/Settings';
  static const String logout = '$authentication/logout';

  static const String financialReport = '/financialReports';
  static const String generalReport = '$financialReport/generalReports/financialManagement';
  static const String generalPurchasesReport = '$financialReport/generalReports/purchases/summary';
  static const String purchasesBarChartData = '$financialReport/purchases/charts';
  static const String usersPurchases = '$financialReport/purchases/users';
  static const String revenueBarChartData = '$financialReport/financialManagement/orders/charts';
  static const String usersGeneralReports = '$financialReport/financialManagement/topSpecialists';


  static const String termsPage = '/sections/pages/terms';
  static const String helpCenterPage = 'help_center_page';
}
