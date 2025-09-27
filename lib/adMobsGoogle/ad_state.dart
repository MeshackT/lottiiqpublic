import 'dart:async';
import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdState {
  Future<InitializationStatus> initialization;

  AdState(this.initialization);

  // test
  // final adUnitIdAndroid = 'ca-app-pub-3940256099942544/6300978111';
  final adUnitIdAndroid = 'ca-app-pub-8173475718118247/6873982143';
  final adUnitIdIos = 'ca-app-pub-3940256099942544/2934735716'; // not used

  String get bannerAdUnitId => Platform.isAndroid ? adUnitIdAndroid : "";

  BannerAd? _bannerAd;
  Timer? _reloadTimer;
  static const Duration reloadDelay = Duration(minutes: 2);

  BannerAdListener get bannerAdListener => _bannerAdListener;

  final BannerAdListener _bannerAdListener = BannerAdListener(
    onAdLoaded: (ad) => print("Banner loaded: ${ad.adUnitId}"),
    onAdClosed: (ad) => print("Banner closed: ${ad.adUnitId}"),
    onAdFailedToLoad: (ad, error) =>
        print("Banner failed: ${ad.adUnitId} $error"),
    onAdOpened: (ad) => print("Banner opened: ${ad.adUnitId}"),
    onAdImpression: (ad) {},
  );

  /// Load Banner Ad
  void loadBannerAd() {
    _bannerAd?.dispose(); // dispose previous ad if any
    _bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          print("Banner loaded: ${ad.adUnitId}");
        },
        onAdFailedToLoad: (ad, error) {
          print("Banner failed: ${ad.adUnitId} $error");
          ad.dispose();
          _bannerAd = null;
          _scheduleReload();
        },
        onAdClosed: (ad) {
          print("Banner closed: ${ad.adUnitId}");
          ad.dispose();
          _bannerAd = null;
          _scheduleReload();
        },
        onAdOpened: (ad) => print("Banner opened: ${ad.adUnitId}"),
        onAdImpression: (ad) {},
      ),
    );

    _bannerAd!.load();
  }

  /// Schedule reload after 2 minutes
  void _scheduleReload() {
    _reloadTimer?.cancel();
    _reloadTimer = Timer(reloadDelay, () {
      loadBannerAd();
    });
  }

  /// Dispose Banner Ad
  void dispose() {
    _bannerAd?.dispose();
    _reloadTimer?.cancel();
  }

  /// Getter to use in UI
  BannerAd? get bannerAd => _bannerAd;
}
