final class DeepLinks {
  DeepLinks._();

  static const String introScreen = '/intro_screen';

  // **************************
  // * Authentication links   *
  // **************************
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';

  // **************************
  // * App links              *
  // **************************
  static const String navigationBar = '/navigation_bar';
  static const String reservationManagement =
      '$navigationBar/reservation_management';
  static const String newReservation = '$reservationManagement/new_reservation';
  static const String home = '/home';

  static const String placePicker = '/place_picker';
  static const String servicesManagement = '/services_management';
  static const String appointmentsHistory = '/appointments_history';
  static const String purchasesHistory = '/purchases_history';
}
