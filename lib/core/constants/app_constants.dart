class AppConstants {
  static const String baseUrl = 'http://localhost:8080/api';
  static const String websocketUrl = 'http://localhost:8080/ws';
  static const String contentType = 'application/json';

  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String signupEndpoint = '/auth/register';
  static const String verifyOtpEndpoint = '/auth/verify-otp';
  static const String resendOtpEndpoint = '/auth/resend-otp';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';
  static const String profileEndpoint = '/profile';
  static const String ordersEndpoint = '/orders';
  static const String menuEndpoint = '/menu-items';
  static const String analyticsEndpoint = '/analytics';
  static const String reviewsEndpoint = '/reviews';
  static const String notificationsEndpoint = '/notifications';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String hotelKey = 'hotel_data';
  static const String darkModeKey = 'dark_mode';
  static const String languageKey = 'language';
  static const String notificationSettingsKey = 'notification_settings';

  // Validation Patterns
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phonePattern = r'^\d{10}$';
  static const String passwordPattern =
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$';

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const double cardBorderRadius = 12.0;

  // App Limits
  static const int maxImageCount = 5;
  static const int maxImageSize = 5242880; // 5MB
  static const int otpLength = 6;
  static const int otpExpirySeconds = 300; // 5 minutes

  // Order Status
  static const String orderStatusNew = 'NEW';
  static const String orderStatusAccepted = 'ACCEPTED';
  static const String orderStatusPreparing = 'PREPARING';
  static const String orderStatusReady = 'READY';
  static const String orderStatusPickedUp = 'PICKED_UP';
  static const String orderStatusDelivered = 'DELIVERED';
  static const String orderStatusCancelled = 'CANCELLED';

  // Dish Types
  static const String dishTypeVeg = 'VEG';
  static const String dishTypeNonVeg = 'NON_VEG';
  static const String dishTypeVegan = 'VEGAN';
  static const String dishTypeEgg = 'EGG';
}
