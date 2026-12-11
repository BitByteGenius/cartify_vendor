class ApiConstants {
  ApiConstants._();

  /// Temporary development toggle: allows any non-empty number/email and
  /// password to enter HomeShellScreen if backend login fails or is offline.
  /// Set to `false` before production release.
  static const bool devBypassLogin = true;

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get hasCustomBaseUrl => _envBaseUrl.isNotEmpty;

  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:5000/api/';

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl.endsWith('/') ? _envBaseUrl : '$_envBaseUrl/';
    }
    return 'http://localhost:5000/api/';
  }

  // Vendor Authentication endpoints
  static const String vendorLogin = 'vendor/auth/login';
  static const String vendorMe = 'vendor/auth/me';
  static const String vendorLogout = 'vendor/auth/logout';
  static const String vendorForgotPassword = 'vendor/auth/forgot-password';
  static String vendorResetPassword(String token) =>
      'vendor/auth/reset-password/$token';

  // Dashboard
  static const String vendorDashboard = 'vendor/dashboard';

  // Categories & Products
  static const String vendorCategories = 'vendor/categories';
  static const String vendorProducts = 'vendor/products';
  static String vendorProductById(String id) => 'vendor/products/$id';
  static String vendorProductStatus(String id) => 'vendor/products/$id/status';
  static const String vendorUploadProductImages =
      'vendor/products/upload-images';

  // Inventory
  static const String vendorInventory = 'vendor/inventory';
  static String vendorInventoryAdjust(String productId) =>
      'vendor/inventory/$productId/adjust';
  static const String vendorInventoryHistory = 'vendor/inventory/history';
  static String vendorProductInventoryHistory(String productId) =>
      'vendor/inventory/$productId/history';

  // Orders
  static const String vendorOrders = 'vendor/orders';
  static String vendorOrderById(String id) => 'vendor/orders/$id';
  static String vendorOrderAccept(String id) => 'vendor/orders/$id/accept';
  static String vendorOrderReject(String id) => 'vendor/orders/$id/reject';
  static String vendorOrderStatus(String id) => 'vendor/orders/$id/status';
  static String vendorOrderInvoice(String id) => 'vendor/orders/$id/invoice';

  // Earnings & Finance
  static const String vendorEarnings = 'vendor/earnings';
  static const String vendorEarningsReport = 'vendor/earnings/report';

  // Analytics & Offers
  static const String vendorAnalytics = 'vendor/analytics';
  static const String vendorOffers = 'vendor/offers';
  static String vendorOfferByProduct(String productId) =>
      'vendor/offers/$productId';
  static String vendorOfferToggle(String productId) =>
      'vendor/offers/$productId/toggle';

  // Notifications & Profile
  static const String vendorNotifications = 'vendor/notifications';
  static const String vendorNotificationsReadAll =
      'vendor/notifications/read-all';
  static String vendorNotificationRead(String id) =>
      'vendor/notifications/$id/read';
  static const String vendorProfile = 'vendor/profile';
  static const String vendorProfileLogo = 'vendor/profile/logo';
  static const String vendorChangePassword = 'vendor/profile/change-password';
}
