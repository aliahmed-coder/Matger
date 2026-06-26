// lib/resources/features/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import features
import 'package:e_commerce/resources/features/auth/screen/login_screen.dart';
import 'package:e_commerce/resources/features/cart/cart_screen.dart';
import 'package:e_commerce/resources/features/favorites/favorites_screen.dart';
import 'package:e_commerce/resources/features/home/home_screen.dart';
import 'package:e_commerce/resources/features/profile/profile_screen.dart';
import 'package:e_commerce/resources/features/scaffold_with_nav_bar/scaffold_with_nav_bar.dart';
import 'package:e_commerce/resources/features/checkout/checkout_screen.dart';

// Additional Profile Nested Screens
import '../addresses_details/shipping_addresses_screen.dart';
import '../payment_methods/payment_methods_screen.dart';
import '../settings_screen/settings_screen.dart';
import '../product_details/product_details_screen.dart';
import '../order_history/order_history_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',

  // --- INTEGRATED AUTHENTICATION GUARD ---
  redirect: (context, state) async {
    final prefs = await SharedPreferences.getInstance();
    final hasToken = prefs.getString('auth_token') != null;
    final isGoingToLogin = state.uri.toString() == '/login';

    if (!hasToken && !isGoingToLogin) {
      return '/login';
    }
    if (hasToken && isGoingToLogin) {
      return '/';
    }
    return null;
  },

  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),

    // Top-Level Checkout Route
    GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
        routes: [
          // 1. ADDED HERE: For when accessed during Checkout
          GoRoute(
            path: 'shipping-addresses',
            builder: (context, state) => const ShippingAddressesScreen(),
          ),
          GoRoute(
            path: 'payment-methods',
            builder: (context, state) => const PaymentMethodsScreen(),
          ),
        ]
    ),

    // Main Tab-Bar Navigation Layout Structure
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'product_details',
                  builder: (context, state) {
                    final product = state.extra as Map<String, dynamic>;
                    return ProductDetailsScreen(product: product);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cart',
              builder: (context, state) => const CartScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  // Edit Profile Route Removed!
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'order-history',
                    builder: (context, state) => const OrderHistoryScreen(),
                  ),
                  // 2. KEPT HERE: For when accessed from the Profile Tab
                  GoRoute(
                    path: 'shipping-addresses',
                    builder: (context, state) => const ShippingAddressesScreen(),
                  ),
                  GoRoute(
                    path: 'payment-methods',
                    builder: (context, state) => const PaymentMethodsScreen(),
                  ),
                ]
            ),
          ],
        ),
      ],
    )
  ],
);