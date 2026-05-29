import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/firestore_seeder.dart';

import 'models/app_provider.dart';
import 'models/product.dart';

import 'theme/app_theme.dart';

import 'screens/auth/auth_wrapper.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

import 'screens/welcome_screen.dart';

import 'screens/home/home_screen.dart';
import 'screens/home/category_screen.dart';

import 'screens/product/product_detail_screen.dart';

import 'screens/cart/cart_screen.dart';

import 'screens/checkout/checkout_screen.dart';

import 'screens/wishlist_screen.dart';

import 'screens/profile/profile_screen.dart';

import 'screens/track_order_screen.dart';

import 'screens/orders/order_history_screen.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  // FIREBASE INIT
  if (kIsWeb) {

    await Firebase.initializeApp(

      options: const FirebaseOptions(

        apiKey:
            "AIzaSyC-6-FY4Fb_jKKbaVJmm7HMZDb2Um1JZIM",

        authDomain:
            "amr-fashion.firebaseapp.com",

        projectId:
            "amr-fashion",

        storageBucket:
            "amr-fashion.firebasestorage.app",

        messagingSenderId:
            "36878443558",

        appId:
            "1:36878443558:web:48ea83507018246b0ab2e7",
      ),
    );

  } else {

    await Firebase.initializeApp();
  }

  await FirestoreSeeder.seedProducts();

  runApp(

    ChangeNotifierProvider(

      create: (_) {

        final provider =
            AppProvider();

        // AUTO LOAD
        provider.loadCart();
        provider.loadWishlist();
        provider.loadAddress();

        return provider;
      },

      child: const AmrFashionApp(),
    ),
  );
}

class AmrFashionApp
    extends StatelessWidget {

  const AmrFashionApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner:
          false,

      title: 'AMR Fashion',

      theme: AppTheme.theme,

      // AUTO LOGIN CHECK
      home: const AuthWrapper(),

      routes: {

        '/welcome': (context) =>
            const WelcomeScreen(),

        '/login': (context) =>
            const LoginScreen(),

        '/register': (context) =>
            const RegisterScreen(),

        '/home': (context) =>
            const HomeScreen(),

        '/cart': (context) =>
            const CartScreen(),

        '/checkout': (context) =>
            const CheckoutScreen(),

        '/wishlist': (context) =>
            const WishlistScreen(),

        '/profile': (context) =>
            const ProfileScreen(),

        '/track-order': (context) =>
            const TrackOrderScreen(),

        '/orders': (context) =>
            const OrderHistoryScreen(),

      },

      onGenerateRoute: (settings) {

        // PRODUCT PAGE
        if (settings.name ==
            '/product') {

          final product =
              settings.arguments
                  as Product;

          return MaterialPageRoute(

            builder: (_) =>
                ProductDetailScreen(
              product: product,
            ),
          );
        }

        // CATEGORY PAGE
        if (settings.name
                ?.startsWith(
                    '/category/') ??
            false) {

          final category =
              settings.name!
                  .replaceFirst(
                      '/category/',
                      '');

          final categoryLabel =
              _getCategoryLabel(
            category,
          );

          return MaterialPageRoute(

            builder: (_) =>
                CategoryScreen(
              category: category,
              label: categoryLabel,
            ),
          );
        }

        return null;
      },
    );
  }

  static String _getCategoryLabel(
      String category) {

    switch (category) {

      case 'men':
        return 'Men';

      case 'women':
        return 'Women';

      case 'kids':
        return 'Kids';

      case 'beauty':
        return 'Beauty';

      default:
        return 'Products';
    }
  }
}