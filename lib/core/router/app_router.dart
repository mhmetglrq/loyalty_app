import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/earn/presentation/earn_screen.dart';
import '../../features/tier/presentation/tier_screen.dart';

class AppRoutes {
  static const String auth = '/auth';
  static const String earn = '/earn';
  static const String tier = '/tier';
}

final appRouter = GoRouter(
  initialLocation: '/auth',

  redirect: (context, state) {
    // TODO: replace with real auth check (e.g. via Riverpod provider)
    const bool isLoggedIn = bool.fromEnvironment('AUTH_LOGGED_IN');
    final onAuthPage = state.matchedLocation.startsWith('/auth');
    if (!isLoggedIn && !onAuthPage) return '/auth';
    if (isLoggedIn && onAuthPage) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/auth',
      name: AppRoutes.auth,
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/earn',
      name: AppRoutes.earn,
      builder: (context, state) => const EarnScreen(),
    ),
    GoRoute(
      path: '/tier',
      name: AppRoutes.tier,
      builder: (context, state) => const TierScreen(),
    ),
  ],
);
