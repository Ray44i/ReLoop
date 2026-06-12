class AppConstants {
  static const String appName = 'ReLoop';

  // user roles used for navigation and permissions
  static const String consumerRole = 'consumer';
  static const String providerRole = 'provider';
  static const String adminRole = 'admin';

  // food categories used in filters and forms
  static const List<String> categories = [
    'Bakery',
    'Cafe',
    'Restaurant',
    'Market',
    'Grocery',
  ];

  // order status values used across order flow
  static const List<String> orderStatuses = [
    'Pending',
    'Confirmed',
    'Ready for Pickup',
    'Completed',
    'Cancelled',
  ];
}