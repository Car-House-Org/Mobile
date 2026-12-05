class Routes {
  Routes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String terms = '/terms';
  static const String completeProfile = '/complete-profile';
  static const String addVehicle = '/add-vehicle';
  static const String home = '/home';
  static const String bookings = '/bookings';
  static const String vehicles = '/vehicles';
  static const String profile = '/profile';
  static const String garageDetails = '/garage/:id';
  static const String editProfile = '/edit-profile';
  static const String favoriteGarages = '/favorite-garages';
  static const String notifications = '/profile/notifications';
  static const String notificationSettings = '/profile/notifications/settings';
  static const String paymentMethods = '/payment-methods';
  static const String addEditCard = '/payment-methods/card';
  static const String selectFloor = '/booking/select-floor/:garageId';
  static const String bookingCheckout = '/booking/checkout';
  static const String activeTicket = '/booking/ticket';

  static String garageDetailsPath(String id) => '/garage/$id';
  static String selectFloorPath(String garageId) =>
      '/booking/select-floor/$garageId';
}
