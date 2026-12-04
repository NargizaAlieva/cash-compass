import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/injection_container.dart';
import 'package:cash_compass/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

const _seedColor = Color(0xFF0F766E);

class CashCompassApp extends StatefulWidget {
  const CashCompassApp({super.key});

  @override
  State<CashCompassApp> createState() => _CashCompassAppState();
}

class _CashCompassAppState extends State<CashCompassApp> {
  late final AuthBloc _authBloc = sl<AuthBloc>()..add(const AuthStarted());
  late final GoRouter _router = createRouter(_authBloc);

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: MaterialApp.router(
        title: 'CashCompass',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: _seedColor),
        darkTheme: ThemeData(
          colorSchemeSeed: _seedColor,
          brightness: Brightness.dark,
        ),
        routerConfig: _router,
      ),
    );
  }
}
