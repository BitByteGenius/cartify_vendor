class ApiConstants {
  ApiConstants._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get hasCustomBaseUrl => _envBaseUrl.isNotEmpty;

  static const String defaultLocalBaseUrl = 'http://localhost:5000/api/';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:5000/api/';

  static String? _runtimeBaseUrl;

  static String normalizeBaseUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return defaultLocalBaseUrl;
    var normalized = trimmed;
    if (!normalized.startsWith('http://') && !normalized.startsWith('https://')) {
      normalized = 'http://$normalized';
    }
    if (!normalized.endsWith('/')) {
      normalized = '$normalized/';
    }
    if (!normalized.endsWith('/api/')) {
      normalized = '${normalized}api/';
    }
    return normalized;
  }

  static void setRuntimeBaseUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      _runtimeBaseUrl = null;
      return;
    }
    _runtimeBaseUrl = normalizeBaseUrl(url);
  }

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return normalizeBaseUrl(_envBaseUrl);
    }
    if (_runtimeBaseUrl != null && _runtimeBaseUrl!.isNotEmpty) {
      return _runtimeBaseUrl!;
    }
    return defaultLocalBaseUrl;
  }

  // Vendor Authentication endpoints
  static const String vendorLogin = 'vendor/auth/login';
  static const String vendorRefresh = 'vendor/auth/refresh';
  static const String vendorMe = 'vendor/auth/me';
  static const String vendorLogout = 'vendor/auth/logout';
  static const String vendorLogoutAll = 'vendor/auth/logout-all';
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
