import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'config/app_config.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'state/store_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // تفعيل إشعارات Firebase في الخلفية دون تعطيل إقلاع التطبيق
  NotificationService.initialize();
  runApp(const LamasatApp());
}

class LamasatApp extends StatelessWidget {
  const LamasatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StoreState()..initialize(),
      child: Consumer<StoreState>(
        builder: (_, state, __) => MaterialApp(
          title: AppConfig.storeName,
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: NotificationService.messengerKey,
          locale: const Locale('ar', 'YE'),
          supportedLocales: const [Locale('ar', 'YE'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.build(false),
          darkTheme: AppTheme.build(true),
          themeMode: state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
