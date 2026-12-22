import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'blocs/auth/auth_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'services/api_service.dart';
import 'services/token_storage.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthCubit _auth;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _auth = AuthCubit(ApiService.instance, TokenStorage())..restoreSession();
    _router = createRouter(_auth);
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ApiService>.value(
      value: ApiService.instance,
      child: BlocProvider<AuthCubit>.value(
        value: _auth,
        child: MaterialApp.router(
          title: 'Vehicle Service Management',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: _router,
        ),
      ),
    );
  }
}
