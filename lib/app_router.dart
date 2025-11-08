import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'state/app_state.dart';
import 'ui/screens/auth_screen.dart';
import 'ui/screens/contacts_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/info_screen.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/trip_new_screen.dart';
import 'ui/screens/trip_waiting_screen.dart';
import 'ui/screens/trips_screen.dart';
import 'ui/screens/welcome_screen.dart';

class AppRouter {
  AppRouter(this.appState)
      : router = GoRouter(
          initialLocation: '/',
          refreshListenable: appState,
          routes: [
            GoRoute(
              path: '/',
              name: 'splash',
              builder: (context, state) => const SplashScreen(),
            ),
            GoRoute(
              path: '/welcome',
              name: 'welcome',
              builder: (context, state) => const WelcomeScreen(),
            ),
            GoRoute(
              path: '/auth',
              name: 'auth',
              builder: (context, state) => const AuthScreen(),
            ),
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/trip/new',
              name: 'trip_new',
              builder: (context, state) => const TripNewScreen(),
            ),
            GoRoute(
              path: '/trip/waiting',
              name: 'trip_waiting',
              builder: (context, state) => const TripWaitingScreen(),
            ),
            GoRoute(
              path: '/trips',
              name: 'trips',
              builder: (context, state) => const TripsScreen(),
            ),
            GoRoute(
              path: '/info',
              name: 'info',
              builder: (context, state) => const InfoScreen(),
            ),
            GoRoute(
              path: '/contacts',
              name: 'contacts',
              builder: (context, state) => const ContactsScreen(),
            ),
          ],
          redirect: (context, state) {
            final loggedIn = appState.isAuthenticated;
            final loggingIn = state.matchedLocation == '/auth';
            final onboarding = state.matchedLocation == '/welcome';
            final splash = state.matchedLocation == '/';

            final requiresAuth = const [
              '/home',
              '/trip/new',
              '/trip/waiting',
              '/trips',
              '/info',
              '/contacts',
            ];

            if (!loggedIn && requiresAuth.contains(state.matchedLocation)) {
              return '/auth';
            }
            if (loggedIn && (loggingIn || onboarding || state.matchedLocation == '/welcome')) {
              return '/home';
            }
            if (!loggedIn && splash) {
              return null;
            }
            return null;
          },
        );

  final AppState appState;
  final GoRouter router;
}

