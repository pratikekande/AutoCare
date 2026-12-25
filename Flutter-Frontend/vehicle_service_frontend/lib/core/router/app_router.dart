import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/auth/auth_cubit.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/dashboard/dashboard_cubit.dart';
import '../../blocs/service_form/service_form_cubit.dart';
import '../../blocs/service_list/service_list_cubit.dart';
import '../../blocs/vehicle_form/vehicle_form_cubit.dart';
import '../../blocs/vehicle_list/vehicle_list_bloc.dart';
import '../../blocs/vehicle_list/vehicle_list_event.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/setup_screen.dart';
import '../../screens/auth/splash_screen.dart';
import '../../screens/dashboard_screen.dart';
import '../../screens/services/service_form_screen.dart';
import '../../screens/services/service_list_screen.dart';
import '../../screens/vehicles/vehicle_form_screen.dart';
import '../../screens/vehicles/vehicle_list_screen.dart';
import '../../services/api_service.dart';
import '../../widgets/app_shell.dart';

import '../../blocs/vehicle_detail/vehicle_detail_cubit.dart';
import '../../screens/vehicles/vehicle_detail_screen.dart';

Page<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);

/// Tells GoRouter to re-run `redirect` whenever the auth status changes.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Stream<AuthState> stream) {
    _sub = stream.map((s) => s.status).distinct().listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthStatus> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createRouter(AuthCubit auth) => GoRouter(
  initialLocation: '/',
  refreshListenable: _AuthRefresh(auth.stream),
  redirect: (context, state) {
    final location = state.matchedLocation;
    final atLogin = location == '/login';
    final atSplash = location == '/splash';
    final atSetup = location == '/setup';

    switch (auth.state.status) {
      case AuthStatus.unknown:
        return atSplash ? null : '/splash';
      case AuthStatus.needsSetup:
        return atSetup ? null : '/setup';
      case AuthStatus.unauthenticated:
        return atLogin ? null : '/login';
      case AuthStatus.authenticated:
        return (atLogin || atSplash || atSetup) ? '/' : null;
    }
  },
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) => _page(state, const SplashScreen()),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => _page(state, const LoginScreen()),
    ),
    GoRoute(
      path: '/setup',
      pageBuilder: (context, state) => _page(state, const SetupScreen()),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [

        GoRoute(
          path: '/',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) => DashboardCubit(c.read<ApiService>())..load(),
              child: const DashboardScreen(),
            ),
          ),
        ),

        // ---- Vehicles ----
        GoRoute(
          path: '/vehicles',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) => VehicleListBloc(c.read<ApiService>())
                ..add(const VehicleListStarted()),
              child: const VehicleListScreen(),
            ),
          ),
        ),
        GoRoute(
          path: '/vehicles/add',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) => VehicleFormCubit(c.read<ApiService>()),
              child: const VehicleFormScreen(),
            ),
          ),
        ),
        GoRoute(
          path: '/vehicles/:id',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) =>
                  VehicleDetailCubit(c.read<ApiService>(), _id(state))..load(),
              child: const VehicleDetailScreen(),
            ),
          ),
        ),
        GoRoute(
          path: '/vehicles/edit/:id',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) =>
                  VehicleFormCubit(c.read<ApiService>(), id: _id(state))
                    ..load(),
              child: const VehicleFormScreen(),
            ),
          ),
        ),

        // ---- Service records ----
        GoRoute(
          path: '/services',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) => ServiceListCubit(c.read<ApiService>())..load(),
              child: const ServiceListScreen(),
            ),
          ),
        ),
        GoRoute(
          path: '/services/add',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) => ServiceFormCubit(c.read<ApiService>())..load(),
              child: const ServiceFormScreen(),
            ),
          ),
        ),
        GoRoute(
          path: '/services/edit/:id',
          pageBuilder: (context, state) => _page(
            state,
            BlocProvider(
              create: (c) =>
                  ServiceFormCubit(c.read<ApiService>(), id: _id(state))
                    ..load(),
              child: const ServiceFormScreen(),
            ),
          ),
        ),
      ],
    ),
  ],
);
