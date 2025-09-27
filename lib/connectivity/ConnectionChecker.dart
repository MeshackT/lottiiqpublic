import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../theme/myColor.dart';

class ConnectionChecker {
  static final Connectivity _connectivity = Connectivity();
  static bool _isConnected = false;
  static Timer? _timer;

  /// Check all available network types
  static Future<bool> checkInternetConnectivity() async {
    List<ConnectivityResult> results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  /// Start periodic connection checking
  static void startConnectionCheck({
    Duration interval = const Duration(seconds: 30),
  }) {
    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(interval, (timer) async {
      _isConnected = await checkInternetConnectivity();
      if (!_isConnected) {
        showNoInternetToast();
      }
    });
  }

  /// Stop the connection checker
  static void stopConnectionCheck() {
    _timer?.cancel();
    _timer = null;
  }

  /// Show a toast when no internet is available
  static void showNoInternetToast() {
    Fluttertoast.showToast(
      backgroundColor: AppColors.pGreenOpacity,
      msg: "No internet connection.",
      textColor: AppColors.whiteText,
      toastLength: Toast.LENGTH_LONG,
    );
  }

  /// Optional: listen to live connectivity changes using a stream
  static StreamSubscription<List<ConnectivityResult>>? _subscription;

  static void listenToConnectivityChanges() {
    _subscription?.cancel();
    _subscription = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      bool connected = results.any(
        (result) => result != ConnectivityResult.none,
      );
      if (!connected) {
        showNoInternetToast();
      }
    });
  }

  static void cancelConnectivityListener() {
    _subscription?.cancel();
    _subscription = null;
  }
}
