import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'app_router.dart';
import 'state/app_state.dart';
import 'ui/theme.dart';

void main() {
  Intl.defaultLocale = 'ru';
  runApp(const InvoTaxiApp());
}

class InvoTaxiApp extends StatefulWidget {
  const InvoTaxiApp({super.key});

  @override
  State<InvoTaxiApp> createState() => _InvoTaxiAppState();
}

class _InvoTaxiAppState extends State<InvoTaxiApp> {
  late final AppState _appState;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appState = AppState();
    _appRouter = AppRouter(_appState);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _appState,
      child: MaterialApp.router(
        title: 'Инво Такси',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        routerConfig: _appRouter.router,
        builder: (context, child) {
          return ScrollConfiguration(
            behavior: const _AppScrollBehavior(),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}

class _AppScrollBehavior extends ScrollBehavior {
  const _AppScrollBehavior();

  @override
  Widget buildViewportChrome(BuildContext context, Widget child, AxisDirection axisDirection) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}

