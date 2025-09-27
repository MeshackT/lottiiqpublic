import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdHelper {
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-8173475718118247/6873982143'; //production
      // return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      // test
      // return 'ca-app-pub-8173475718118247/1294336494'; //production
      return 'ca-app-pub-3940256099942544/7049598008';
      // return 'ca-app-pub-3940256099942544/1033173712';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/3964253750';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static const AdRequest request = AdRequest();

  static InterstitialAd? interstitialAd;
  static InterstitialAd? interstitialAd2;

  static Timer? _reloadTimer;
  static const Duration reloadDelay = Duration(minutes: 2);

  // --- INTERSTITIAL AD 1 ---
  static void createInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          print('InterstitialAd loaded.');
          interstitialAd = ad;
          interstitialAd!.setImmersiveMode(true);
        },
        onAdFailedToLoad: (error) {
          print('InterstitialAd failed to load: $error');
          interstitialAd = null;
          _scheduleReload(createInterstitialAd);
        },
      ),
    );
  }

  // --- INTERSTITIAL AD 2 ---
  static void createInterstitialAd2() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: request,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          print('InterstitialAd2 loaded.');
          interstitialAd2 = ad;
          interstitialAd2!.setImmersiveMode(true);
        },
        onAdFailedToLoad: (error) {
          print('InterstitialAd2 failed to load: $error');
          interstitialAd2 = null;
          _scheduleReload(createInterstitialAd2);
        },
      ),
    );
  }

  // --- SHOW INTERSTITIAL 1 ---
  static void showInterstitialAd({required VoidCallback onAdDismissed}) {
    if (interstitialAd == null) {
      print('InterstitialAd not ready. Scheduling reload.');
      _scheduleReload(createInterstitialAd);
      onAdDismissed();
      return;
    }

    interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        interstitialAd = null;
        _scheduleReload(createInterstitialAd);
        onAdDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        interstitialAd = null;
        _scheduleReload(createInterstitialAd);
        onAdDismissed();
      },
    );

    interstitialAd!.show();
    interstitialAd = null;
  }

  // --- SHOW INTERSTITIAL 2 ---
  static void showInterstitialAd2({required VoidCallback onAdDismissed}) {
    if (interstitialAd2 == null) {
      print('InterstitialAd2 not ready. Scheduling reload.');
      _scheduleReload(createInterstitialAd2);
      onAdDismissed();
      return;
    }

    interstitialAd2!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        interstitialAd2 = null;
        _scheduleReload(createInterstitialAd2);
        onAdDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        interstitialAd2 = null;
        _scheduleReload(createInterstitialAd2);
        onAdDismissed();
      },
    );

    interstitialAd2!.show();
    interstitialAd2 = null;
  }

  // --- SCHEDULE RELOAD ---
  static void _scheduleReload(VoidCallback loader) {
    _reloadTimer?.cancel();
    _reloadTimer = Timer(reloadDelay, () {
      loader();
    });
  }
}
