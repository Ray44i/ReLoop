import 'package:flutter/material.dart';

import '../../screens/admin/admin_dashboard.dart';
import '../../screens/admin/admin_orders_page.dart';
import '../../screens/admin/management_page.dart';
import '../../screens/common/auth_page.dart';
import '../../screens/common/profile_page.dart';
import '../../screens/common/splash_page.dart';
import '../../screens/consumer/consumer_nav_page.dart';
import '../../screens/consumer/favorites_page.dart';
import '../../screens/consumer/food_detail_page.dart';
import '../../screens/consumer/home_page.dart';
import '../../screens/consumer/map_view_page.dart';
import '../../screens/consumer/orders_page.dart';
import '../../screens/consumer/payment_page.dart';
import '../../screens/provider/add_food_page.dart';
import '../../screens/provider/manage_listings_page.dart';
import '../../screens/provider/provider_dashboard.dart';
import '../../screens/provider/reservations_page.dart';
import '../../screens/provider/store_profile_page.dart';

class AppRoutes {
  //  common screens routers
  static const String splash = '/'; // cuz its the main page in the app the welcome page its path is very short
  static const String auth = '/auth';
  static const String profile = '/profile';

  // consumer routers
  static const String consumerNav = '/consumer-nav';
  static const String home = '/home';
  static const String foodDetail = '/food-detail';
  static const String favorites = '/favorites';
  static const String orders = '/orders';
  static const String mapView = '/map-view';
  static const String payment = '/payment';

  // provider
  static const String providerDashboard = '/provider-dashboard';
  static const String addFood = '/add-food';
  static const String manageListings = '/manage-listings';
  static const String reservations = '/reservations';
  static const String storeProfile = '/store-profile';

  // admin related router
  static const String adminDashboard = '/admin-dashboard';
  static const String management = '/management';
  static const String adminOrders = '/admin-orders';

  //ROUTES  logic overall
  static final Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashPage(),
    auth: (context) => const AuthPage(),
    profile: (context) => const ProfilePage(),

    consumerNav: (context) => const ConsumerNavPage(),
    home: (context) => const HomePage(),
    foodDetail: (context) => const FoodDetailPage(),
    favorites: (context) => const FavoritesPage(),
    orders: (context) => const OrdersPage(),
    mapView: (context) => const MapViewPage(),
    payment: (context) => const PaymentPage(),

    providerDashboard: (context) => const ProviderDashboard(),
    addFood: (context) => const AddFoodPage(),
    manageListings: (context) => const ManageListingsPage(),
    reservations: (context) => const ReservationsPage(),
    storeProfile: (context) => const StoreProfilePage(),

    adminDashboard: (context) => const AdminDashboard(),
    management: (context) => const ManagementPage(),
    adminOrders: (context) => const AdminOrdersPage(),
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return _errorRoute('Route not found: ${settings.name}');
  }

  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text('Navigation Error'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}