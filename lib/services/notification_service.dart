import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {}
}

class NotificationService {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static const MethodChannel _nativeChannel =
      MethodChannel('com.lamasat.store/notifications');
  static bool _initialized = false;
  static bool isSubscribed = false;

  static Future<void> _ensureFirebase() async {
    if (Firebase.apps.isEmpty) {
      if (kIsWeb) {
        await Firebase.initializeApp(options: _webOptions);
      } else {
        await Firebase.initializeApp();
      }
    }
  }

  /// التحقق الفعلي من حالة إذن الإشعارات في النظام
  static Future<bool> isPermissionGranted() async {
    try {
      await _ensureFirebase();
      final settings =
          await FirebaseMessaging.instance.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }

  /// فتح شاشة إعدادات إشعارات التطبيق مباشرة بضغطة واحدة في أندرويد
  static Future<void> openAppNotificationSettings() async {
    if (kIsWeb) return;
    try {
      await _nativeChannel.invokeMethod('openNotificationSettings');
    } catch (_) {}
  }

  // إعدادات Firebase Web الخاصة بمشروع my-khalil-929bf
  static const FirebaseOptions _webOptions = FirebaseOptions(
    apiKey: 'AIzaSyDPYf4kSZOjfSMHz5AOju64I8RmZ-5Av6c',
    authDomain: 'my-khalil-929bf.firebaseapp.com',
    projectId: 'my-khalil-929bf',
    storageBucket: 'my-khalil-929bf.firebasestorage.app',
    messagingSenderId: '132226170517',
    appId: '1:132226170517:web:2faa5ff6cb3a55aff2259c',
  );

  static const String _webVapidKey =
      'BIJVZhI52iDpfbhehgTKnOMktUX_g-ABfHyYBymjrqJCpwYgGXqqbqaolQ5VxOYbpMUjOQBfoqQg5RZpEWMXfm0';

  /// تهيئة Firebase Messaging وطلب الإذن وتسجيل التوكن في سيرفر المتجر
  static Future<bool> initialize() async {
    try {
      await _ensureFirebase();

      final messaging = FirebaseMessaging.instance;

      if (!_initialized) {
        _initialized = true;

        if (!kIsWeb) {
          FirebaseMessaging.onBackgroundMessage(
            firebaseMessagingBackgroundHandler,
          );
          await messaging.setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );
        }

        // عرض إشعار واضح داخل التطبيق عند وصوله والتطبيق مفتوح
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          final title = message.notification?.title ??
              message.data['title']?.toString() ??
              AppConfig.storeName;
          final body = message.notification?.body ??
              message.data['body']?.toString() ??
              '';
          if (title.isEmpty && body.isEmpty) return;

          messengerKey.currentState?.showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: LamasatColors.blue,
              duration: const Duration(seconds: 5),
              content: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: LamasatColors.orangeLight,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            fontSize: 13.5,
                          ),
                        ),
                        if (body.isNotEmpty)
                          Text(
                            body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });

        // إعادة التسجيل تلقائياً عند تجديد التوكن
        messaging.onTokenRefresh.listen((newToken) {
          _sendTokenToWorker(newToken, force: true);
        });
      }

      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;

      if (!granted) {
        isSubscribed = false;
        return false;
      }

      final token = kIsWeb
          ? await messaging.getToken(vapidKey: _webVapidKey)
          : await messaging.getToken();

      if (token != null && token.isNotEmpty) {
        await _sendTokenToWorker(token);
        isSubscribed = true;
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _sendTokenToWorker(
    String token, {
    bool force = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastToken = prefs.getString('fcmSubscribedToken');
      if (!force && lastToken == token) return;

      final res = await http
          .post(
            Uri.parse('${AppConfig.workerUrl}/api/subscribe-notification'),
            headers: const {
              'Content-Type': 'application/json',
              'X-Store-ID': AppConfig.storeId,
            },
            body: jsonEncode({'token': token}),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        await prefs.setString('fcmSubscribedToken', token);
      }
    } catch (_) {}
  }
}
