class ApiService {
  static String baseUrl = 'https://mobileconnect.nevadahomelessalliance.org';
  //static String baseUrl = 'https://cc40-103-159-73-129.ngrok-free.app';
  static String token = 'access';
  static String refreshToken = 'refresh';

  static String loginEndpoint = '/api/accounts/login/';
  static String logoutEndpoint = '/api/accounts/logout/';
  static String googleSignupEndpoint = '/api/accounts/social/google/';
  static String appleSignupEndpoint = '/api/accounts/social/apple/';

  static String registerEndpoint = '/api/accounts/signup/';

  static String userProfileEndpoint = '/api/accounts/profile/';
  static String updateProfileEndpoint = '/api/accounts/profile/';

  static String forgotPassOtpRequest =
      '/api/accounts/forgot-password/request-otp/';
  static String forgotPassOtpVerify =
      '/api/accounts/forgot-password/verify-otp/';
  static String resetPasswordEndpoint = '/api/accounts/forgot-password/reset/';

  static String requestAlerts = '/api/alerts/';
  static String alertDetails = '/api/alerts/';

  static String chat = '/api/chatbot/chat/';
  static String chatSessions = '/api/chatbot/sessions/';
  static String specificChatSessions = '/api/chatbot/sessions/';
  static String deleteChatSession = '/api/chatbot/sessions/';
  static String placeDetailsEndpoint = '/api/accounts/profile/';

  static String addFavoriteEndpoint = '/api/search/favorites/add/';
  static String fetchFavoriteEndpoint = '/api/search/favorites/';

  static String notificationEndpoint = '/api/notifications/';
  static String deleteAccountEndpoint = '/api/accounts/delete-account/';
}
