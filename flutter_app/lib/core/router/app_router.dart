import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../features/auth/splash_page.dart';
import '../../features/auth/onboarding_page.dart';
import '../../features/auth/login_page.dart';
import '../../features/home/home_wrapper.dart';
import '../../features/stalls/stall_list_page.dart';
import '../../features/stalls/stall_detail_page.dart';
import '../../features/cart/cart_page.dart';
import '../../features/checkout/checkout_page.dart';
import '../../features/payment/payment_page.dart';
import '../../features/payment/payment_result_page.dart';
import '../../features/orders/orders_page.dart';
import '../../features/orders/order_detail_page.dart';
import '../../features/coupons/coupons_page.dart';
import '../../features/points/points_page.dart';
import '../../features/profile/profile_page.dart';

import '../../features/merchant/merchant_login_page.dart';
import '../../features/merchant/merchant_dashboard_page.dart';
import '../../features/merchant/merchant_order_detail_page.dart';
import '../../features/merchant/merchant_stats_page.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    routes: [
      // ============ Auth ============
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),

      // ============ Main (Student) ============
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeWrapper(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, state) => const HomeTabPage(),
                routes: [
                  GoRoute(
                    path: 'stall-detail/:id',
                    builder: (_, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return StallDetailPage(stallId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stalls',
                builder: (_, __) => const StallListPage(),
                routes: [
                  GoRoute(
                    path: 'detail/:id',
                    builder: (_, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return StallDetailPage(stallId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (_, __) => const OrdersPage(),
                routes: [
                  GoRoute(
                    path: 'detail/:id',
                    builder: (_, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return OrderDetailPage(orderId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/coupons',
                builder: (_, __) => const CouponsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'points',
                    builder: (_, __) => const PointsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // ============ Cart & Checkout ============
      GoRoute(
        path: '/cart',
        builder: (_, __) => const CartPage(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (_, state) {
          final stallId = state.uri.queryParameters['stallId'] ?? '';
          return CheckoutPage(stallId: stallId);
        },
      ),

      // ============ Payment ============
      GoRoute(
        path: '/payment',
        builder: (_, state) {
          final orderId = state.uri.queryParameters['orderId'] ?? '';
          final amount = double.tryParse(state.uri.queryParameters['amount'] ?? '0') ?? 0;
          return PaymentPage(orderId: orderId, amount: amount);
        },
      ),
      GoRoute(
        path: '/payment/result',
        builder: (_, state) {
          final success = state.uri.queryParameters['success'] == 'true';
          final orderId = state.uri.queryParameters['orderId'] ?? '';
          return PaymentResultPage(success: success, orderId: orderId);
        },
      ),

      // ============ Merchant ============
      GoRoute(
        path: '/merchant/login',
        builder: (_, __) => const MerchantLoginPage(),
      ),
      GoRoute(
        path: '/merchant/dashboard',
        builder: (_, __) => const MerchantDashboardPage(),
        routes: [
          GoRoute(
            path: 'order/:id',
            builder: (_, state) {
              final id = state.pathParameters['id'] ?? '';
              return MerchantOrderDetailPage(orderId: id);
            },
          ),
          GoRoute(
            path: 'stats',
            builder: (_, __) => const MerchantStatsPage(),
          ),
        ],
      ),
    ],

    // 404
    errorBuilder: (_, state) => Scaffold(
      body: Center(
        child: Text('页面不存在: ${state.error}'),
      ),
    ),
  );
}
