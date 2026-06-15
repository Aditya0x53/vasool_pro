import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';
import 'package:vasool_pro/features/auth/presentation/login_screen.dart';
import 'package:vasool_pro/features/auth/presentation/pin_lock_screen.dart';
import 'package:vasool_pro/features/splash/presentation/splash_screen.dart';
import 'package:vasool_pro/features/dashboard/presentation/main_shell.dart';
import 'package:vasool_pro/features/collection/presentation/quick_pay_screen.dart';
import 'package:vasool_pro/features/collection/presentation/receipt_screen.dart';
import 'package:vasool_pro/features/customers/presentation/customer_form_screen.dart';
import 'package:vasool_pro/features/customers/presentation/customer_profile_screen.dart';
import 'package:vasool_pro/features/loans/presentation/loan_form_screen.dart';
import 'package:vasool_pro/features/areas/presentation/areas_screen.dart';
import 'package:vasool_pro/features/dashboard/presentation/global_search_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final publicRoutes = ['/splash', '/login', '/pin'];
      final isPublic = publicRoutes.contains(loc);

      if (authState.isLoading && loc == '/splash') return null;

      if (!authState.isAuthenticated) {
        return isPublic ? null : '/login';
      }

      if (loc == '/splash' || loc == '/login') return '/home';
      if (authState.requiresPin && loc != '/pin') return '/pin';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/pin',
        builder: (_, __) => const PinLockScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      GoRoute(
        path: '/quick-pay',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const QuickPayScreen(),
      ),
      GoRoute(
        path: '/receipt/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => ReceiptScreen(
          collectionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/customers/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const CustomerFormScreen(),
      ),
      GoRoute(
        path: '/customers/:id/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => CustomerFormScreen(
          customerId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/customers/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => CustomerProfileScreen(
          customerId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/loans/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => LoanFormScreen(
          customerId: state.uri.queryParameters['customerId'],
        ),
      ),
      GoRoute(
        path: '/areas',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AreasScreen(),
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const GlobalSearchScreen(),
      ),
    ],
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}

final shellTabIndexProvider = StateProvider<int>((ref) => 0);
