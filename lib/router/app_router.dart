import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/login/login_screen.dart';
import '../screens/volunteer/volunteer_dashboard_screen.dart';
import '../screens/volunteer/house_detail_screen.dart';
import '../screens/survey/survey_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/privacy/privacy_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final volunteer = authState.valueOrNull;
      final isLoggedIn = volunteer != null;
      final isLoginPage = state.matchedLocation == '/login';
      final isDashboard = state.matchedLocation == '/dashboard';
      final isPrivacy = state.matchedLocation == '/privacy';

      // Allow public pages without auth
      if (isDashboard || isPrivacy) return null;

      // While loading, stay on current page
      if (isLoading) return null;

      // Not logged in → go to login
      if (!isLoggedIn && !isLoginPage) return '/login';

      // Logged in but on login page → go to volunteer home
      if (isLoggedIn && isLoginPage) return '/volunteer';

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/volunteer',
        name: 'volunteer',
        builder: (context, state) => const VolunteerDashboardScreen(),
      ),
      GoRoute(
        path: '/volunteer/house/:id',
        name: 'houseDetail',
        builder: (context, state) {
          final houseId = state.pathParameters['id']!;
          return HouseDetailScreen(houseId: houseId);
        },
      ),
      GoRoute(
        path: '/survey/:residentId',
        name: 'survey',
        builder: (context, state) {
          final residentId = state.pathParameters['residentId']!;
          final houseId = state.uri.queryParameters['houseId'] ?? '';
          return SurveyScreen(residentId: residentId, houseId: houseId);
        },
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/map',
        name: 'map',
        builder: (context, state) => const MapScreen(),
      ),
      GoRoute(
        path: '/privacy',
        name: 'privacy',
        builder: (context, state) => const PrivacyScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
});
