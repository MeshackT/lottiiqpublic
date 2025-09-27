import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:lottoiq/main.dart';
import 'package:lottoiq/theme/myColor.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

FirebaseAnalytics analytics = FirebaseAnalytics.instance;

final Logger logger = Logger(printer: PrettyPrinter(colors: true));

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Define action IDs as constants to ensure consistency
class NotificationActions {
  static const String copy = 'copy';
  static const String share = 'share';
  static const String dismiss = 'dismiss';
  static const String open = 'open';
}

class LocalNotificationService {
  static const String channelId = 'default_notification_channel';
  static const String channelName = 'Default Notifications';
  static const String channelDescription =
      'This channel is used for default notifications.';
  static const String fcmProjectId = 'lottoiq';

  static AccessCredentials? _cachedCredentials;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    channelId,
    channelName,
    description: channelDescription,
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  /// Background handler for action button tap
  @pragma('vm:entry-point')
  static Future<void> onDidReceiveBackgroundNotificationResponse(
    NotificationResponse response,
  ) async {
    final rawPayload = response.payload ?? '';
    final actionId = response.actionId;

    logger.i('🔁 Background action: actionId=$actionId | payload=$rawPayload');

    try {
      if (actionId == NotificationActions.dismiss) {
        logger.i('User tapped on Dismiss in background');
        // Perform non-UI dismiss logic here, e.g., mark notification as read in Firebase
      }

      if (rawPayload.isNotEmpty) {
        final parsed = jsonDecode(rawPayload);
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('pending_payload', rawPayload);

        if (actionId != null && actionId.isNotEmpty) {
          await prefs.setString('pending_action', actionId);
          logger.i('Saved action $actionId for later processing');
        } else {
          logger.w('⚠️ Action ID is null or empty, skipping saving');
        }
      } else {
        logger.w('⚠️ Payload is empty, skipping parsing and saving');
      }
    } catch (e) {
      logger.e('❌ Error parsing background response: $e');
    }
  }

  /// Foreground handler for notification response
  static Future<void> onDidReceiveNotificationResponse(
    NotificationResponse response,
  ) async {
    final rawPayload = response.payload ?? '';
    final actionId = response.actionId;
    final context = navigatorKey.currentContext;

    logger.i('📲 Action triggered: actionId=$actionId, payload=$rawPayload');

    if (rawPayload.isEmpty) {
      logger.w('⚠️ Empty payload, skipping');
      return;
    }

    // Save action if context is unavailable
    if (context == null) {
      logger.w('⚠️ Context unavailable, saving action for later');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pending_action', actionId ?? '');
      await prefs.setString('pending_payload', rawPayload);
      return;
    }

    try {
      final parsed = jsonDecode(rawPayload);
      if (!parsed.containsKey('messageId') ||
          !parsed.containsKey('lottoNumbers')) {
        logger.e('Invalid payload: missing messageId or lottoNumbers');
        return;
      }
      final lottoNumbers = parsed['lottoNumbers'] as String?;
      final messageId = parsed['messageId'] as String?;
      final notificationId = parsed['id'] != null
          ? int.tryParse(parsed['id'].toString()) ?? 1000
          : 1000;

      if (lottoNumbers == null || messageId == null) {
        logger.e('Invalid payload: lottoNumbers or messageId is null');
        return;
      }

      if (actionId == NotificationActions.dismiss) {
        await _popNotification(notificationId);
        logger.i('Dismissed notification $notificationId');
      } else if (actionId == NotificationActions.copy) {
        await _copyToClipboard(lottoNumbers);
      } else if (actionId == NotificationActions.share) {
        await _shareText(context, lottoNumbers);
      } else if (actionId == NotificationActions.open) {
        if (messageId == 'lotto') {
          Navigator.pushReplacementNamed(context, '/home');
          await Future.delayed(Duration(milliseconds: 300));
          await showLottoDialog(lottoNumbers);
        } else if (messageId == 'messages') {
          Navigator.pushNamed(context, '/messages');
        }
      } else {
        // Default action: open relevant screen
        if (messageId == 'lotto') {
          Navigator.pushReplacementNamed(context, '/home');
          await Future.delayed(Duration(milliseconds: 300));
          await showLottoDialog(lottoNumbers);
        } else if (messageId == 'messages') {
          Navigator.pushNamed(context, '/messages');
        }
      }
    } catch (e) {
      logger.e('❌ Error handling foreground notification: $e');
    }
  }

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await subscribeToTopic();

    await flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          onDidReceiveBackgroundNotificationResponse,
    );

    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(_channel);
      logger.i('Notification channel created successfully');
    } else {
      logger.e('Failed to resolve AndroidFlutterLocalNotificationsPlugin');
    }

    // Request notification permission
    if (!await requestNotificationPermissionUnified()) {
      logger.w('Notification permission denied');
      final context = navigatorKey.currentContext;
      if (context != null) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Notification Permission Required'),
            content: Text(
              'Please enable notifications in settings to receive lotto updates.',
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await openAppSettings();
                },
                child: Text('Open Settings'),
              ),
            ],
          ),
        );
      }
    }

    // Check battery optimization
    await requestBatteryOptimizationExemption();

    // On Message
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final data = message.data;
      final messageId = data['messageId'];
      final lottoNumbers = data['lottoNumbers'];
      final payload = jsonEncode(data);
      final context = navigatorKey.currentContext;

      logger.i('📥 Foreground FCM: $data');

      // Always show the notification
      await showNotificationWithActions(payload);

      // Handle UI logic if context is available
      if (context != null) {
        if (messageId == 'lotto') {
          showLottoDialog(lottoNumbers);
        } else if (messageId == 'messages') {
          Navigator.pushReplacementNamed(context, '/messages');
        } else {
          Navigator.pushNamed(context, '/messages');
        }
      } else {
        logger.w('⚠️ Context unavailable for FCM message handling');
      }
    });

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _handlePendingAction();
  }

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    await Firebase.initializeApp();

    final notification = message.notification;
    final data = message.data;

    logger.i('🔁 Background Message Received: ${data['messageId']}');
    logger.i('🔁 Background Message ID: ${message.messageId}');
    logger.i('📦 Payload Data: $data');

    if (notification != null) {
      List<AndroidNotificationAction> actions;

      if (data['messageId'] == 'messages') {
        actions = [
          AndroidNotificationAction(NotificationActions.open, 'Open'),
          AndroidNotificationAction(NotificationActions.dismiss, 'Dismiss'),
        ];
      } else {
        actions = [
          AndroidNotificationAction(NotificationActions.copy, 'Copy'),
          AndroidNotificationAction(NotificationActions.share, 'Share'),
          AndroidNotificationAction(
            NotificationActions.dismiss,
            'Dismiss',
            cancelNotification: true,
          ),
        ];
      }

      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        color: AppColors.pBlackOpacity,
        actions: actions,
      );

      final details = NotificationDetails(android: androidDetails);

      await flutterLocalNotificationsPlugin.show(
        int.tryParse(data['id']?.toString() ?? '') ?? 1001,
        notification.title,
        notification.body,
        details,
        payload: jsonEncode(data),
      );
    }
  }

  static Future<void> showNotificationWithActions(String payload) async {
    final data = jsonDecode(payload);
    final messageId = data['messageId'] ?? '';

    List<AndroidNotificationAction> actions;

    if (messageId == 'messages') {
      actions = [
        AndroidNotificationAction(NotificationActions.open, 'Open'),
        AndroidNotificationAction(NotificationActions.dismiss, 'Dismiss'),
      ];
    } else {
      actions = [
        AndroidNotificationAction(NotificationActions.copy, 'Copy'),
        AndroidNotificationAction(NotificationActions.share, 'Share'),
        AndroidNotificationAction(
          NotificationActions.dismiss,
          'Dismiss',
          cancelNotification: true,
        ),
      ];
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      color: AppColors.pBlackOpacity,
      colorized: true,
      actions: actions,
    );

    final details = NotificationDetails(android: androidDetails);

    final notificationId = int.tryParse(data['id']?.toString() ?? '') != null
        ? int.parse(data['id'].toString())
        : 1001;

    logger.i(
      'Showing notification with ID: $notificationId, payload: $payload',
    );

    if (messageId == 'messages') {
      final title = data['title'];
      final body = data['body'];

      await flutterLocalNotificationsPlugin.show(
        notificationId,
        title,
        body,
        details,
        payload: payload,
      );
    } else if (messageId == 'lotto') {
      await flutterLocalNotificationsPlugin.show(
        notificationId,
        data['title'] ?? '',
        data['lottoNumbers'] ?? data['body'] ?? '',
        details,
        payload: payload,
      );
    } else {
      await flutterLocalNotificationsPlugin.show(
        notificationId,
        data['title'] ?? '',
        data['body'] ?? '',
        details,
        payload: payload,
      );
    }
  }

  static Future<bool> requestNotificationPermissionUnified() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        final status = await Permission.notification.request();
        logger.i('Notification permission status: ${status}');
        return status.isGranted;
      }
      return true; // Android < 13 does not require runtime permission
    } else if (Platform.isIOS) {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      logger.i('iOS notification settings: ${settings.authorizationStatus}');
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    }
    return false;
  }

  static Future<void> requestBatteryOptimizationExemption() async {
    if (Platform.isAndroid) {
      final status = await Permission.ignoreBatteryOptimizations.request();
      if (status.isGranted) {
        logger.i('Battery optimization exemption granted');
      } else {
        logger.w('Battery optimization exemption denied');
        final context = navigatorKey.currentContext;
        if (context != null) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Battery Optimization'),
              content: Text(
                'Please disable battery optimization for reliable notifications.',
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await openAppSettings();
                  },
                  child: Text('Open Settings'),
                ),
              ],
            ),
          );
        }
      }
    }
  }

  static Future<String> generateFCMAccessToken() async {
    if (_cachedCredentials != null &&
        DateTime.now().toUtc().isBefore(
          _cachedCredentials!.accessToken.expiry,
        )) {
      return _cachedCredentials!.accessToken.data;
    }

    try {
      final file = await rootBundle.loadString('assets/serviceAccount.json');
      final credentials = ServiceAccountCredentials.fromJson(json.decode(file));

      final accessCredentials = await obtainAccessCredentialsViaServiceAccount(
        credentials,
        ["https://www.googleapis.com/auth/firebase.messaging"],
        http.Client(),
      );

      _cachedCredentials = accessCredentials;
      return accessCredentials.accessToken.data;
    } catch (e) {
      logger.e("Token generation error: $e");
      return "";
    }
  }

  static Future<void> subscribeToTopic() async {
    try {
      await FirebaseMessaging.instance.subscribeToTopic("lottiiq");
      logger.i("Subscribed to topic: lottiiq");
    } catch (e) {
      logger.e("Topic subscription error: $e");
    }
  }

  static Future<void> sendNotificationToDeviceToken(
    String title,
    String body,
    String accessToken,
    String messageId,
    String lottoNumbers,
  ) async {
    try {
      final deviceToken = await FirebaseMessaging.instance.getToken();
      if (deviceToken == null) {
        logger.e("❌ Device token is null");
        return;
      } else {
        logger.i("Device token: $deviceToken");
      }

      final lottoNew = lottoNumbers.split(',').map((e) => e.trim()).toList();
      var url = Uri.parse(
        "https://fcm.googleapis.com/v1/projects/$fcmProjectId/messages:send",
      );

      var payload = {
        "message": {
          "token": deviceToken,
          "notification": {"title": title, "body": body},
          "android": {
            "priority": "high",
            "notification": {"channel_id": channelId},
          },
          "apns": {
            "headers": {"apns-priority": "10"},
            "payload": {
              "aps": {"category": "LOTTO_ACTIONS"},
            },
          },
          "data": {
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            "title": title,
            "body": body,
            "messageId": messageId,
            "lottoNumbers": lottoNew.join(','),
            "id": Random().nextInt(10000).toString(),
          },
        },
      };

      var headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      };

      var response = await http.post(
        url,
        headers: headers,
        body: json.encode(payload),
      );
      logger.i(
        "Send device notification response: ${response.statusCode} ${response.body}",
      );
    } catch (e) {
      logger.e("Device notification error: $e");
    }
  }

  static Future<void> sendNotificationToLottiiqTopic(
    String title,
    String body,
    String accessToken,
    String message,
    String lottoNumbers,
  ) async {
    try {
      final lottoNew = lottoNumbers.split(',').map((e) => e.trim()).toList();

      var url = Uri.parse(
        "https://fcm.googleapis.com/v1/projects/$fcmProjectId/messages:send",
      );

      var payload = {
        "message": {
          "topic": "lottiiq",
          "notification": {"title": title, "body": body},
          "android": {"priority": "high"},
          "apns": {
            "headers": {"apns-priority": "10"},
          },
          "data": {
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            "title": title,
            "body": body,
            "messageId": message,
            "lottoNumbers": lottoNew.join(','),
          },
        },
      };

      var headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      };

      var response = await http.post(
        url,
        headers: headers,
        body: json.encode(payload),
      );
      logger.i(
        "Send notification response: ${response.statusCode} ${response.body}",
      );
    } catch (e) {
      logger.e("Notification error: $e");
    }
  }

  static Future<void> _copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      Fluttertoast.showToast(
        msg: "Copied!",
        backgroundColor: AppColors.pGreenOpacity,
        textColor: AppColors.whiteText,
        toastLength: Toast.LENGTH_LONG,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to copy: $e",
        backgroundColor: AppColors.pGreenOpacity,
        textColor: AppColors.whiteText,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  static Future<void> _shareText(BuildContext context, String text) async {
    try {
      final box = context.findRenderObject() as RenderBox?;
      if (box == null) {
        logger.w('⚠️ RenderBox unavailable for sharing');
        return;
      }

      final params = ShareParams(
        text: 'My Daily lotto numbers for $text\n\nShared from LottiIQ',
        title: 'LottoIQ Suggestion',
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      );

      final result = await SharePlus.instance.share(params);
      if (result.status == ShareResultStatus.success) {
        Fluttertoast.showToast(
          msg: "Shared successfully",
          backgroundColor: AppColors.pGreenOpacity,
          textColor: AppColors.whiteText,
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Share failed: $e",
        backgroundColor: AppColors.pGreenOpacity,
        textColor: AppColors.whiteText,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  static Future<void> _popNotification(dynamic notificationId) async {
    await flutterLocalNotificationsPlugin.cancel(notificationId);
    logger.i('🗑️ Notification $notificationId dismissed');
  }

  static Future<void> showLottoDialog(String numbersText) async {
    final context = navigatorKey.currentContext;
    if (context == null) {
      logger.w('⚠️ Context unavailable for showing lotto dialog');
      return;
    }
    if (numbersText.isEmpty) {
      logger.w('⚠️ Empty numbersText, skipping dialog');
      return;
    }
    final numbers = numbersText.split(',').map((e) => e.trim()).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          '🎯 Lotto Numbers',
          style: TextStyle(color: AppColors.whiteText, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(color: AppColors.pWhiteOpacity),
            Wrap(
              spacing: 8,
              children: numbers
                  .map(
                    (num) => Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.greenAccent),
                      ),
                      child: Text(
                        num,
                        style: const TextStyle(
                          color: AppColors.whiteText,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            icon: Icon(Icons.share, color: AppColors.iconWhite),
            label: Text(
              'Share',
              style: TextStyle(color: AppColors.whiteText, fontSize: 12),
            ),
            onPressed: () => _shareText(context, numbersText),
          ),
          TextButton(
            child: Text(
              'Close',
              style: TextStyle(color: AppColors.whiteText, fontSize: 12),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  static Future<void> _handlePendingAction() async {
    final prefs = await SharedPreferences.getInstance();
    final action = prefs.getString('pending_action');
    final payload = prefs.getString('pending_payload');

    if (action != null && payload != null) {
      logger.i('🔄 Recovering terminated state action=$action');
      await prefs.remove('pending_action');
      await prefs.remove('pending_payload');
      await onDidReceiveNotificationResponse(
        NotificationResponse(
          payload: payload,
          actionId: action,
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
        ),
      );
    }
  }

  static String generateLottoNumbers() {
    final random = Random();
    final Set<int> lottoNumbers = {};

    while (lottoNumbers.length < 6) {
      lottoNumbers.add(random.nextInt(36) + 1);
    }

    final sorted = lottoNumbers.toList()..sort();
    return sorted.join(', ');
  }

  static Future<void> scheduleDailyLottoNotificationIfNeeded() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final String? lastScheduled = prefs.getString('last_lotto_notification');

    if (lastScheduled == today) {
      return;
    }

    final lottoNumbers = generateLottoNumbers();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _showLottoNotification(lottoNumbers);
    });

    await prefs.setString('last_lotto_notification', today);
  }

  static Future<void> _showLottoNotification(String lottoNumbers) async {
    tz.initializeTimeZones();

    final now = tz.TZDateTime.now(tz.local);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      999,
      'Daily Lotto Numbers',
      lottoNumbers,
      now.add(const Duration(seconds: 1)),
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          actions: [
            AndroidNotificationAction(NotificationActions.copy, 'Copy'),
            AndroidNotificationAction(NotificationActions.share, 'Share'),
            AndroidNotificationAction(
              NotificationActions.dismiss,
              'Dismiss',
              cancelNotification: true,
            ),
          ],
        ),
      ),
      payload: jsonEncode({
        'route': '/home',
        'messageId': 'lotto',
        'lottoNumbers': lottoNumbers,
        'id': 999,
      }),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  static Future<void> testNotification() async {
    final payload = jsonEncode({
      'messageId': 'lotto',
      'lottoNumbers': '1, 2, 3, 4, 5, 6',
      'id': '1001',
      'title': 'Test Notification',
      'body': 'Test Body',
    });
    await showNotificationWithActions(payload);
  }
}
