import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/config/env.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/groups/providers/groups_provider.dart';
import 'features/tasks/providers/tasks_provider.dart';
import 'features/ai/providers/ai_provider.dart';
import 'features/meetups/providers/meetups_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Validate API configuration
  if (!Env.isConfigured) {
    print('⚠️  Missing API keys: ${Env.missingKeys.join(', ')}');
    print(
        'Run with: flutter run --dart-define=GEMINI_API_KEY=xxx --dart-define=SENDGRID_API_KEY=xxx --dart-define=MAPS_API_KEY=xxx');
  }

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ThinkHubApp());
}

class ThinkHubApp extends StatelessWidget {
  const ThinkHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GroupsProvider()),
        ChangeNotifierProvider(create: (_) => TasksProvider()),
        ChangeNotifierProvider(create: (_) => AIProvider()),
        ChangeNotifierProvider(create: (_) => MeetupsProvider()),
      ],
      child: MaterialApp.router(
        title: 'ThinkHub',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
