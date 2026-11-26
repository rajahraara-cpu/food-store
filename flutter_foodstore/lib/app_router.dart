
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_foodstore/bloc/auth/auth_bloc.dart';
import 'package:flutter_foodstore/bloc/cart/cart_bloc.dart';
import 'package:flutter_foodstore/bloc/category/category_cubit.dart';
import 'package:flutter_foodstore/bloc/order/order_cubit.dart';
import 'package:flutter_foodstore/bloc/product/product_cubit.dart';
import 'package:flutter_foodstore/bloc/profile/profile_bloc.dart';
import 'package:flutter_foodstore/bloc/reviewproduct/review_product_cubit.dart';

import 'package:flutter_foodstore/page/auth/login_page.dart';
import 'package:flutter_foodstore/page/auth/register_page.dart';
import 'package:flutter_foodstore/page/cart_page.dart';
import 'package:flutter_foodstore/page/checkout/checkout_page.dart'; // BARU
import 'package:flutter_foodstore/page/dashboard_page.dart';
import 'package:flutter_foodstore/page/home_page.dart';
import 'package:flutter_foodstore/page/midtrans/midtrans_payment_page.dart';
import 'package:flutter_foodstore/page/order/order_detail_page.dart';
import 'package:flutter_foodstore/page/order_page.dart';
import 'package:flutter_foodstore/page/product/all_product_page.dart';
import 'package:flutter_foodstore/page/product/detail_product_page.dart';
import 'package:flutter_foodstore/page/product/product_by_category_page.dart';
import 'package:flutter_foodstore/page/profile_page.dart';

import 'package:flutter_foodstore/resource/model/category_model.dart';
import 'package:flutter_foodstore/resource/remote/home_remote_resource.dart';
import 'package:flutter_foodstore/resource/remote/order_remote_resource.dart';

import 'package:go_router/go_router.dart';

class AppRouter {
  final AuthBloc authBloc;
  final OrderRemoteResource orderRemoteResource;
  final HomeRemoteResource homeRemoteResource;

  AppRouter({
    required this.authBloc,
    required this.orderRemoteResource,
    required this.homeRemoteResource,
  });

  late final GoRouter router = GoRouter(
    refreshListenable: GoRouterRefreshStream(authBloc.stream),

    initialLocation: '/dashboard/home',

    redirect: (context, state) {
      final authState = authBloc.state;

      final isLoggedIn = authState is Authenticated;

      final currentLocation = state.matchedLocation;

      // Halaman yang membutuhkan login
      final protectedRoutes = [
        '/dashboard/order',
        '/dashboard/profile',
        '/dashboard/cart',
        '/orderDetail',
        '/midtransPayment',
        '/checkout', // BARU: checkout membutuhkan login
      ];

      final isProtected = protectedRoutes.any(
        (route) => currentLocation.startsWith(route),
      );

      // Jika belum login dan membuka halaman protected
      if (!isLoggedIn && isProtected) {
        return '/login';
      }

      // Jika sudah login tetapi membuka login/register
      if (isLoggedIn &&
          (currentLocation == '/login' ||
              currentLocation == '/register')) {
        return '/dashboard/home';
      }

      return null;
    },

    routes: [
      // DASHBOARD SHELL
      ShellRoute(
        builder: (context, state, child) {
          return DashboardPage(child: child);
        },

        routes: [
          GoRoute(
            path: '/dashboard/home',
            builder: (context, state) {
              return HomePage();
            },
          ),

          GoRoute(
            path: '/dashboard/order',
            builder: (context, state) {
              return BlocProvider(
                create: (context) => OrderCubit(orderRemoteResource)
                  ..fetchOrders(isRefresh: true),
                child: OrderPage(),
              );
            },
          ),

          // CART
          GoRoute(
            path: '/dashboard/cart',
            builder: (context, state) {
              context.read<CartBloc>().add(
                    const CartEvent.fetchCart(),
                  );

              return CartPage();
            },
          ),

          // PROFILE
          GoRoute(
            path: '/dashboard/profile',
            builder: (context, state) {
              context.read<ProfileBloc>().add(
                    const ProfileEvent.loadProfile(),
                  );

              return ProfilePage();
            },
          ),
        ],
      ),

      // LOGIN
      GoRoute(
        path: '/login',
        builder: (context, state) {
          return const LoginPage();
        },
      ),

      // REGISTER
      GoRoute(
        path: '/register',
        builder: (context, state) {
          return RegisterPage();
        },
      ),

      // CHECKOUT - BARU
      GoRoute(
        path: '/checkout',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final totalPrice = extra?['totalPrice'] as int? ?? 0;
          final totalWeight = extra?['totalWeight'] as int? ?? 0;

          return CheckoutPage(
            totalPrice: totalPrice,
            totalWeight: totalWeight,
          );
        },
      ),

      // DETAIL ORDER
      GoRoute(
        path: '/orderDetail/:snapToken',
        builder: (context, state) {
          final snapToken =
              state.pathParameters['snapToken'] ?? '';

          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) =>
                    OrderCubit(orderRemoteResource)
                      ..detailOrder(snapToken),
              ),
              BlocProvider(
                create: (context) =>
                    ReviewProductCubit(orderRemoteResource),
              ),
            ],
            child: OrderDetailPage(),
          );
        },
      ),

      // PEMBAYARAN MIDTRANS
      GoRoute(
        path: '/midtransPayment/:snapToken',
        builder: (context, state) {
          return MidtransPaymentPage(
            snapToken: state.pathParameters['snapToken'] ?? '',
          );
        },
      ),

      // SEMUA PRODUK
      GoRoute(
        path: '/allProducts',
        builder: (context, state) => BlocProvider(
          create: (context) =>
              ProductCubit(homeRemoteResource)
                ..fetchProduct(isRefresh: true),
          child: AllProductPage(),
        ),
      ),

      // DETAIL PRODUK
      GoRoute(
        path: '/detailProduct/:slug',
        builder: (context, state) {
          return BlocProvider(
            create: (context) => ProductCubit(homeRemoteResource)
              ..detailProduct(
                state.pathParameters['slug'] ?? '',
              ),
            child: DetailProductPage(),
          );
        },
      ),

      // PRODUK PER KATEGORI
      GoRoute(
        path: '/productByCategory',
        builder: (context, state) {
          final category = state.extra;

          if (category is! CategoryModel) {
            return const Scaffold(
              body: Center(
                child: Text('Category not found'),
              ),
            );
          }

          return BlocProvider(
            create: (context) =>
                CategoryCubit(homeRemoteResource)
                  ..fetchCategoryBySlug(category.slug ?? ''),
            child: ProductByCategoryPage(
              categoryName: category.name ?? '',
            ),
          );
        },
      ),
    ],
  );
}

// Helper untuk refresh GoRouter dari AuthBloc stream
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
