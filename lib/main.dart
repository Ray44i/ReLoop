import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:firebase_core/firebase_core.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'logic/providers/admin_provider.dart';
import 'logic/providers/auth_provider.dart';
import 'logic/providers/food_provider.dart';
import 'logic/providers/order_provider.dart';
import 'logic/providers/payment_provider.dart';
import 'logic/providers/rating_provider.dart';
import 'logic/providers/store_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is kept commented because this project currently uses SQLite.
  // await Firebase.initializeApp();

  runApp(const ReLoopApp());
}

class ReLoopApp extends StatelessWidget {
  const ReLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // all app providers are registered here so screens can access them
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FoodProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => StoreProvider()),
        ChangeNotifierProvider(create: (_) => RatingProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ReLoop',
        theme: AppTheme.lightTheme,

        // app starts from splash page then navigates based on role
        initialRoute: AppRoutes.splash,
        routes: AppRoutes.routes,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}