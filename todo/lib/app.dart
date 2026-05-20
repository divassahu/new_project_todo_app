import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo/providers/theme_providers.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/todo_provider.dart';
import 'screens/login/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProviders>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'Notes & Todo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themMode,
          home: const _AuthGate(),
        );
      },
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

// WHY StatefulWidget now:
// We need to track previous auth state to detect LOGIN event
// StatelessWidget has no memory of previous state
class _AuthGateState extends State<_AuthGate> {
  bool _wasAuthenticated = false;

  @override
  Widget build(BuildContext context) {
    final authStatus = context.watch<AuthProvider>().status;
    final isAuthenticated = authStatus == AuthStatus.authenticated;

    // WHY this check: detects the exact moment user logs in
    // _wasAuthenticated = false → isAuthenticated = true = LOGIN EVENT
    if (isAuthenticated && !_wasAuthenticated) {
      _wasAuthenticated = true;

      // WHY addPostFrameCallback: cannot call setState/provider
      // during build phase — wait for frame to complete first
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Fresh fetch every time user logs in
          context.read<TodoProvider>().refreshOnLogin();
        }
      });
    }

    // Detect logout — reset flag so next login triggers fetch again
    if (!isAuthenticated && _wasAuthenticated) {
      _wasAuthenticated = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<TodoProvider>().clearAll();
        }
      });
    }

    return switch (authStatus) {
      AuthStatus.authenticated => const DashboardScreen(),
      AuthStatus.initial ||
      AuthStatus.loading ||
      AuthStatus.error => const LoginScreen(),
    };
  }
}
