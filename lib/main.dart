// main.dart
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottoiq/adMobsGoogle/ad_cubit/ad_cubit.dart';
import 'package:lottoiq/adMobsGoogle/ad_state.dart';
import 'package:lottoiq/authentication/auth/auth_bloc.dart';
import 'package:lottoiq/authentication/pages/login_page.dart';
import 'package:lottoiq/authentication/pages/profile.dart';
import 'package:lottoiq/authentication/pages/register_page.dart';
import 'package:lottoiq/authentication/pages/reset_password_page.dart';
import 'package:lottoiq/connectivity/ConnectionChecker.dart';
import 'package:lottoiq/feedback/my_feedback.dart';
import 'package:lottoiq/firebase_options.dart';
import 'package:lottoiq/home/home.dart';
import 'package:lottoiq/home/lotto_bloc.dart';
import 'package:lottoiq/messages/Pages/messages.dart';
import 'package:lottoiq/messages/bloc/messaging_bloc.dart';
import 'package:lottoiq/notifications/local_notifications.dart';
import 'package:lottoiq/prediction/prediction_bloc.dart';
import 'package:lottoiq/random_prediction/random_prediction_bloc.dart';
import 'package:lottoiq/repository/lotto_repository.dart';
import 'package:lottoiq/repository/messaging_repository.dart';
import 'package:lottoiq/repository/prediction_repository.dart';
import 'package:lottoiq/test.dart';
import 'package:lottoiq/theme/myColor.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Map<String, dynamic>? _initialPayload;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(
    LocalNotificationService.firebaseMessagingBackgroundHandler,
  );
  await LocalNotificationService.initialize();
  ConnectionChecker.startConnectionCheck();
  await MobileAds.instance.initialize(); //ads
  final launchDetails = await flutterLocalNotificationsPlugin
      .getNotificationAppLaunchDetails();

  final response = launchDetails?.notificationResponse;
  final payload = response?.payload;

  if ((launchDetails?.didNotificationLaunchApp ?? false) &&
      payload != null &&
      payload.isNotEmpty) {
    try {
      _initialPayload = jsonDecode(payload);
    } catch (e) {
      debugPrint('❌ Error decoding payload from terminated state: $e');
    }
  }
  LocalNotificationService.scheduleDailyLottoNotificationIfNeeded();

  runApp(MyApp(initialPayload: _initialPayload));
}

class MyApp extends StatelessWidget {
  final Map<String, dynamic>? initialPayload;
  const MyApp({super.key, this.initialPayload});

  @override
  Widget build(BuildContext context) {
    final adState = AdState(MobileAds.instance.initialize()); //ads

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(firebaseAuth: FirebaseAuth.instance),
        ),
        BlocProvider<LottoBloc>(
          create: (_) => LottoBloc(repository: LottoRepository()),
        ),
        BlocProvider<PredictionBloc>(
          create: (_) => PredictionBloc(
            predictionRepository: PredictionRepository(
              firestore: FirebaseFirestore.instance,
            ),
          ),
        ),
        BlocProvider<RandomPredictionBloc>(
          create: (_) => RandomPredictionBloc(),
        ),
        BlocProvider(create: (_) => AdCubit(adState)), // Ad state
      ],
      child: AppWithMessageBloc(initialPayload: initialPayload),
    );
  }
}

class AppWithMessageBloc extends StatefulWidget {
  final Map<String, dynamic>? initialPayload;
  const AppWithMessageBloc({super.key, this.initialPayload});

  @override
  State<AppWithMessageBloc> createState() => _AppWithMessageBlocState();
}

class _AppWithMessageBlocState extends State<AppWithMessageBloc> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static bool dialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleInitialPayload(widget.initialPayload);
    });
  }

  void _handleInitialPayload(Map<String, dynamic>? payload) {
    if (payload == null) return;

    final route = payload['route'] as String?;
    final messageId = payload['messageId'] as String?;
    final lottoNumbers = payload['lottoNumbers'];

    if (messageId == 'messages') {
      navigatorKey.currentState?.pushNamed(
        '/messages',
        arguments: {'messageId': 'messages'},
      );
    } else if (messageId == 'lotto') {
      navigatorKey.currentState?.pushNamed('/home');
      Future.delayed(const Duration(milliseconds: 500), () {
        LocalNotificationService.showLottoDialog(lottoNumbers);
      });
    } else if (route != null) {
      navigatorKey.currentState?.pushNamed(route, arguments: messageId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.pBlackOpacity,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.pBlackOpacity,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'LottoIQ',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          iconTheme: const IconThemeData(color: AppColors.greenText),
          fontFamily: 'Poppins',
        ),
        debugShowCheckedModeBanner: false,
        home: const AuthGate(),
        routes: {
          '/login_page': (context) => LoginPage(),
          '/register_page': (context) => RegisterPage(),
          '/home': (context) => Home(),
          '/my_profile': (context) => MyProfile(),
          '/reset_page': (context) => ResetPasswordPage(),
          '/feedback': (context) => MyFeedback(),
          '/lottoPage': (context) => LottoPage(),
          '/messages': (context) {
            final user = FirebaseAuth.instance.currentUser;
            if (user == null) return const LoginPage();
            return BlocProvider<MessageBloc>(
              create: (_) => MessageBloc(
                MessageRepository(
                  firestore: FirebaseFirestore.instance,
                  currentUserId: user.uid,
                ),
              ),
              child: const Messages(),
            );
          },
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user != null) {
          // Wrap Home with MessageBloc only when user exists
          return BlocProvider<MessageBloc>(
            create: (_) => MessageBloc(
              MessageRepository(
                firestore: FirebaseFirestore.instance,
                currentUserId: user.uid,
              ),
            ),
            child: const Home(),
          );
        } else {
          return LoginPage();
        }
      },
    );
  }
}

// class MyApp extends StatelessWidget {
//   final Map<String, dynamic>? initialPayload;
//   const MyApp({super.key, this.initialPayload});
//
//   @override
//   Widget build(BuildContext context) {
//     final adState = AdState(MobileAds.instance.initialize()); //ads
//
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<AuthBloc>(
//           create: (_) => AuthBloc(firebaseAuth: FirebaseAuth.instance),
//         ),
//         BlocProvider<LottoBloc>(
//           create: (_) => LottoBloc(repository: LottoRepository()),
//         ),
//         BlocProvider<PredictionBloc>(
//           create: (_) => PredictionBloc(
//             predictionRepository: PredictionRepository(
//               firestore: FirebaseFirestore.instance,
//             ),
//           ),
//         ),
//         BlocProvider<RandomPredictionBloc>(
//           create: (_) => RandomPredictionBloc(),
//         ),
//         BlocProvider(create: (_) => AdCubit(adState)), // Ad state
//       ],
//       child: AppWithMessageBloc(initialPayload: initialPayload),
//     );
//   }
// }
//
// class AppWithMessageBloc extends StatefulWidget {
//   final Map<String, dynamic>? initialPayload;
//   const AppWithMessageBloc({super.key, this.initialPayload});
//
//   @override
//   State<AppWithMessageBloc> createState() => _AppWithMessageBlocState();
// }
//
// class _AppWithMessageBlocState extends State<AppWithMessageBloc> {
//   final FirebaseMessaging _messaging = FirebaseMessaging.instance;
//   static bool dialogShown = false;
//   RemoteMessage? _pendingMessage;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final payload = widget.initialPayload;
//       if (payload != null && payload is Map<String, dynamic>) {
//         final route = payload['route'] as String?;
//         final messageId = payload['messageId'] as String?;
//         final lottoNumbers = payload['lottoNumbers'];
//
//         if (messageId == 'messages') {
//           navigatorKey.currentState?.pushNamed(
//             '/messages',
//             arguments: {'messageId': 'messages'},
//           );
//         } else if (messageId == 'lotto') {
//           navigatorKey.currentState?.pushNamed('/home');
//           Future.delayed(const Duration(milliseconds: 500), () {
//             LocalNotificationService.showLottoDialog(lottoNumbers);
//           });
//         } else if (route != null) {
//           navigatorKey.currentState?.pushNamed(route, arguments: messageId);
//         }
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final User? user = FirebaseAuth.instance.currentUser;
//
//     if (user == null) {
//       return _buildMaterialApp();
//     }
//
//     return BlocProvider<MessageBloc>(
//       create: (_) => MessageBloc(
//         MessageRepository(
//           firestore: FirebaseFirestore.instance,
//           currentUserId: user.uid,
//         ),
//       ),
//       child: _buildMaterialApp(),
//     );
//   }
//
//   Widget _buildMaterialApp() {
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: const SystemUiOverlayStyle(
//         statusBarColor: AppColors.pBlackOpacity,
//         statusBarIconBrightness: Brightness.light,
//         statusBarBrightness: Brightness.dark,
//         systemNavigationBarColor: AppColors.pBlackOpacity,
//         systemNavigationBarIconBrightness: Brightness.light,
//       ),
//       child: MaterialApp(
//         navigatorKey: navigatorKey,
//         title: 'LottoIQ',
//         theme: ThemeData(
//           colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//           iconTheme: const IconThemeData(color: AppColors.greenText),
//           fontFamily: 'Poppins',
//         ),
//         debugShowCheckedModeBanner: false,
//         home: const AuthGate(),
//         routes: {
//           '/login_page': (context) => LoginPage(),
//           '/register_page': (context) => RegisterPage(),
//           '/home': (context) => Home(),
//           '/my_profile': (context) => MyProfile(),
//           '/reset_page': (context) => ResetPasswordPage(),
//           '/feedback': (context) => MyFeedback(),
//           '/lottoPage': (context) => LottoPage(),
//           '/messages': (context) {
//             final user = FirebaseAuth.instance.currentUser;
//             if (user == null) return const LoginPage();
//             return BlocProvider<MessageBloc>(
//               create: (_) => MessageBloc(
//                 MessageRepository(
//                   firestore: FirebaseFirestore.instance,
//                   currentUserId: user.uid,
//                 ),
//               ),
//               child: const Messages(),
//             );
//           },
//         },
//       ),
//     );
//   }
// }
//
// class AuthGate extends StatelessWidget {
//   const AuthGate({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<User?>(
//       stream: FirebaseAuth.instance.authStateChanges(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Scaffold(
//             body: Center(child: CircularProgressIndicator()),
//           );
//         }
//
//         if (snapshot.hasData) {
//           return const Home();
//         } else {
//           return LoginPage();
//         }
//       },
//     );
//   }
// }
