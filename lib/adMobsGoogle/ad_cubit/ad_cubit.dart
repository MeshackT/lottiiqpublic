import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottoiq/adMobsGoogle/ad_state.dart';

class AdCubit extends Cubit<List<BannerAd?>> {
  final AdState adState;
  final nativeAdKey = "ca-app-pub-8173475718118247/1411538957";
  // test ad key android
  // final nativeAdKey = "ca-app-pub-3940256099942544/2247696110";
  // ios test
  final nativeAdKeyIOS = "ca-app-pub-3940256099942544/3986624511";

  // Banner ads
  BannerAd? banner1;
  BannerAd? banner2;
  BannerAd? banner3;
  BannerAd? banner4;
  BannerAd? banner5;

  // Native ads as individual declarative variables
  NativeAd? nativeAd1;
  NativeAd? nativeAd2;
  NativeAd? nativeAd3;
  NativeAd? nativeAd4;

  // Track native ad load states
  bool isNativeAd1Loaded = false;
  bool isNativeAd2Loaded = false;
  bool isNativeAd3Loaded = false;
  bool isNativeAd4Loaded = false;

  AdCubit(this.adState) : super([null, null]) {
    _loadBanners();
    _loadNativeAds();
  }

  void _loadBanners() async {
    await adState.initialization;

    banner1 = BannerAd(
      adUnitId: adState.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: adState.bannerAdListener,
    )..load();

    banner2 = BannerAd(
      adUnitId: adState.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: adState.bannerAdListener,
    )..load();

    banner3 = BannerAd(
      adUnitId: adState.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: adState.bannerAdListener,
    )..load();

    banner4 = BannerAd(
      adUnitId: adState.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: adState.bannerAdListener,
    )..load();

    banner5 = BannerAd(
      adUnitId: adState.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: adState.bannerAdListener,
    )..load();

    emit([banner1, banner2, banner3, banner4, banner5]);
  }

  void _loadNativeAds() async {
    await adState.initialization;

    nativeAd1 = NativeAd(
      adUnitId: nativeAdKey,
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isNativeAd1Loaded = true;
          emit(state);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          nativeAd1 = null;
          isNativeAd1Loaded = false;
          emit(state);
        },
      ),
    )..load();

    nativeAd2 = NativeAd(
      adUnitId: nativeAdKey,
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isNativeAd2Loaded = true;
          emit(state);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          nativeAd2 = null;
          isNativeAd2Loaded = false;
          emit(state);
        },
      ),
    )..load();

    nativeAd3 = NativeAd(
      adUnitId: nativeAdKey,
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isNativeAd3Loaded = true;
          emit(state);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          nativeAd3 = null;
          isNativeAd3Loaded = false;
          emit(state);
        },
      ),
    )..load();

    nativeAd4 = NativeAd(
      adUnitId: nativeAdKey,
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          isNativeAd4Loaded = true;
          emit(state);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          nativeAd4 = null;
          isNativeAd4Loaded = false;
          emit(state);
        },
      ),
    )..load();
  }

  @override
  Future<void> close() {
    banner1?.dispose();
    banner2?.dispose();
    banner3?.dispose();
    banner4?.dispose();
    banner5?.dispose();

    nativeAd1?.dispose();
    nativeAd2?.dispose();
    nativeAd3?.dispose();
    nativeAd4?.dispose();

    return super.close();
  }
}
