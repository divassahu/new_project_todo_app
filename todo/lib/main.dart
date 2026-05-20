import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:todo/providers/theme_providers.dart';
import 'app.dart';
import 'data/services/storage_service.dart';
import 'data/services/api_service.dart';
import 'providers/auth_provider.dart';
import 'providers/todo_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  final storageService = StorageService();
  await storageService.init();

  final themeProvider = ThemeProviders();
  await themeProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProviders>(create: (_) => themeProvider),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(storageService)..init(),
        ),
        ChangeNotifierProvider<TodoProvider>(
          create: (_) => TodoProvider(ApiService(), storageService)..init(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
