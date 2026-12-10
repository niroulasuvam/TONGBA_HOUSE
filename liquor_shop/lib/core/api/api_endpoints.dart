class ApiEndpoints {
  // For physical device (your OPPO phone) — must match this machine's current Wi-Fi IPv4
  static const String baseUrl = 'http://192.168.1.74:5000/api';
  // Origin without the /api prefix, for resolving relative asset URLs (e.g. uploaded avatars).
  static const String mediaBaseUrl = 'http://192.168.1.74:5000';
  static const String networkHost = '192.168.1.74';

  // For Android emulator, use:
  // static const String baseUrl = 'http://10.0.2.2:5000/api';

  /// Resolves a possibly-relative asset path (e.g. '/uploads/avatars/x.jpg')
  /// returned by the backend into an absolute URL the app can load.
  static String resolveMediaUrl(String path) {
    if (path.startsWith('http://localhost') || path.startsWith('http://127.0.0.1')) {
      final uri = Uri.parse(path);
      final port = uri.hasPort ? ':${uri.port}' : '';
      return '${uri.scheme}://$networkHost$port${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}';
    }
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$mediaBaseUrl$path';
  }

  // Auth Endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String googleLogin = '/auth/google';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String me = '/auth/me';

  // Same Web OAuth client used by the existing web app's Google Sign-In;
  // registering this app's Android package + SHA-1 under that project lets
  // both surfaces share one Google Cloud project.
  static const String googleServerClientId =
      '1071551627990-ljanof6e4apk6p9bpktcj69moidblcpm.apps.googleusercontent.com';

  // User Endpoints
  static const String users = '/users';
  static const String userProfile = '/users/me';
  static const String userAvatar = '/users/me/avatar';
  static const String userPassword = '/users/me/password';
  static String user(String id) => '/users/$id';
  static String userOrders(String id) => '/users/$id/orders';

  // Product Endpoints
  static const String products = '/products';
  static String product(String id) => '/products/$id';
  static const String brands = '/brands';
  static const String categories = '/categories';
  static const String uploadProductImage = '/upload/products';

  // AI Assistant Endpoints
  static const String aiChat = '/ai/chat';

  // Cart Endpoints
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static String cartItem(String productId) => '/cart/items/$productId';

  // Order Endpoints
  static const String orders = '/orders';
  static String order(String id) => '/orders/$id';

  // Payment, wishlist, and admin endpoints
  static const String payments = '/payments';
  static const String wishlist = '/wishlist';
  static String wishlistItem(String productId) => '/wishlist/$productId';
  static const String dashboardSummary = '/dashboard/summary';

  // Notification endpoints
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static const String notificationsBroadcast = '/notifications/broadcast';
  static String notifyUser(String userId) => '/notifications/users/$userId';
  static String notificationRead(String id) => '/notifications/$id/read';
}
