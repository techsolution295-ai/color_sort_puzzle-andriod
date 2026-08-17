import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'l10n/strings.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_controller.dart';

class ColorSortApp extends StatelessWidget {
  const ColorSortApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = S(app.language);
    final v = app.visuals;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: s.appName,
      locale: Locale(app.language),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: v.accent,
          secondary: v.accent2,
          surface: v.bgTop,
        ),
        textTheme: ThemeData.dark().textTheme,
        scaffoldBackgroundColor: v.bgTop,
      ),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const _AppRoot(),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 480),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: _splashDone
          ? const HomeScreen(key: ValueKey('home'))
          : SplashScreen(
              key: const ValueKey('splash'),
              onFinished: () {
                if (mounted) setState(() => _splashDone = true);
              },
            ),
    );
  }
}
