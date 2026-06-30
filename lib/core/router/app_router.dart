import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/earn/presentation/earn_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/tier/presentation/tier_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String auth = '/auth';
  static const String earn = '/earn';
  static const String tier = '/tier';
}

final appRouter = GoRouter(
  initialLocation: '/auth',
  routes: [
    GoRoute(
      path: '/',
      name: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),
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
