import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speed_guarana/features/admin/products/presentation/screens/manage_menu_screen.dart';
import 'package:speed_guarana/features/auth/presentation/providers/auth_provider.dart';
import 'package:speed_guarana/features/auth/presentation/screens/login_screen.dart';
import 'package:speed_guarana/features/auth/presentation/screens/register_screen.dart';
import 'package:speed_guarana/features/auth/presentation/screens/splash_screen.dart';
import 'package:speed_guarana/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:speed_guarana/features/menu/presentation/screens/menu_screen.dart';
import 'package:speed_guarana/features/moderator/orders/presentation/screens/orders_management_screen.dart';
import 'package:speed_guarana/shared/models/user_model.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuthState = authState.asData?.value;
      final isSplash = state.matchedLocation == '/splash';
      final isAuth = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      // Ainda carregando
      if (authState.isLoading) {
        return isSplash ? null : '/splash';
      }

      // Usuário não autenticado
      if (isAuthState == null) {
        return isAuth ? null : '/login';
      }

      // Usuário autenticado
      if (isSplash || isAuth) {
        return _getHomeRouteByRole(isAuthState.role);
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          onRegisterTap: () => context.go('/register'),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterScreen(
          onLoginTap: () => context.go('/login'),
        ),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MenuScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/manage-menu',
        builder: (context, state) => const ManageMenuScreen(),
      ),
      GoRoute(
        path: '/moderator',
        builder: (context, state) => const OrdersManagementScreen(),
      ),
    ],
  );
});

String _getHomeRouteByRole(UserRole role) {
  switch (role) {
    case UserRole.client:
      return '/home';
    case UserRole.moderator:
      return '/moderator';
    case UserRole.admin:
      return '/admin';
    case UserRole.superAdmin:
      return '/admin'; // Dashboard para super_admin
  }
}

