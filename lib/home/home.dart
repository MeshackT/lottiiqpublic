import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottoiq/adMobsGoogle/ad_cubit/ad_cubit.dart';
import 'package:lottoiq/adMobsGoogle/data.dart';
import 'package:lottoiq/home/events.dart';
import 'package:lottoiq/home/lotto_bloc.dart';
import 'package:lottoiq/home/lotto_state.dart';
import 'package:lottoiq/notifications/local_notifications.dart';
import 'package:lottoiq/prediction/prediction_bloc.dart';
import 'package:lottoiq/prediction/prediction_event.dart';
import 'package:lottoiq/prediction/prediction_state.dart';
import 'package:lottoiq/random_prediction/random_prediction_bloc.dart';
import 'package:lottoiq/random_prediction/random_prediction_event.dart';
import 'package:lottoiq/random_prediction/random_prediction_state.dart';
import 'package:lottoiq/repository/lotto_repository.dart';
import 'package:lottoiq/theme/myColor.dart';
import 'package:share_plus/share_plus.dart';

// Your existing imports here...
class Home extends StatefulWidget {
  static const routeName = '/home_page';

  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;
  late ConfettiController _confettiController;

  bool _showFAB = false;
  BannerAd? bannerAd;
  Timer? _bannerReloadTimer;
  static const Duration bannerReloadDelay = Duration(minutes: 2);

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _showFAB = _tabController.index != 0;
      });
    });

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );

    _loadBannerAd(); // Initial banner load
  }

  void _loadBannerAd() {
    bannerAd?.dispose(); // dispose previous banner
    bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          print("Banner loaded: ${bannerAd?.adUnitId}");
        },
        onAdFailedToLoad: (ad, error) {
          print("Banner failed: ${ad.adUnitId} $error");
          ad.dispose();
          bannerAd = null;
          _scheduleBannerReload();
        },
        onAdClosed: (ad) {
          print("Banner closed: ${ad.adUnitId}");
          ad.dispose();
          bannerAd = null;
          _scheduleBannerReload();
        },
        onAdOpened: (_) {},
        onAdImpression: (_) {},
      ),
    );
    bannerAd!.load();
  }

  void _scheduleBannerReload() {
    _bannerReloadTimer?.cancel();
    _bannerReloadTimer = Timer(bannerReloadDelay, _loadBannerAd);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _confettiController.dispose();
    bannerAd?.dispose();
    _bannerReloadTimer?.cancel();
    AdHelper.interstitialAd?.dispose();
    AdHelper.interstitialAd2?.dispose();
    super.dispose();
  }

  //how do I kee this ad and screen alive?
  @override
  bool get wantKeepAlive => true;

  String generateLottoNumbers() {
    final random = Random();
    final Set<int> lottoNumbers = {};

    while (lottoNumbers.length < 6) {
      lottoNumbers.add(random.nextInt(36) + 1);
    }

    final sorted = lottoNumbers.toList()..sort();
    return sorted.join(', ');
  }

  void showSuccessSnackbar() {
    Fluttertoast.showToast(
      backgroundColor: AppColors.pBlackOpacity,
      msg: "Your lucky numbers have been locked in! 🔐",
      textColor: AppColors.whiteText,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
    ); // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: const Text("Your lucky numbers have been locked in! 🔐"),
    //     behavior: SnackBarBehavior.floating,
    //     backgroundColor: AppColors.greenText,
    //     duration: const Duration(seconds: 3),
    //   ),
    // );
  }

  // This triggers confetti & snackbar after successful action (e.g. saving numbers)
  void onNumbersSavedSuccessfully() {
    _confettiController.play();
    showSuccessSnackbar();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocListener<PredictionBloc, PredictionState>(
      listener: (context, state) {
        if (state is PredictionHotColdGenerated) {
          // showDialog<bool>(
          //   context: context,
          //   builder: (ctx) => AlertDialog(
          //     backgroundColor: AppColors.pBlackOpacity,
          //     title: Text(
          //       'Warm & Cold are ready to view',
          //       style: TextStyle(
          //         fontSize: 14,
          //         color: AppColors.whiteText,
          //         fontWeight: FontWeight.normal,
          //       ),
          //     ),
          //     content: Text(
          //       'Click show to see them based on your lotto type selection.',
          //       style: TextStyle(
          //         fontSize: 10,
          //         color: AppColors.whiteText,
          //         fontWeight: FontWeight.normal,
          //       ),
          //     ),
          //     actions: [
          //       TextButton(
          //         onPressed: () {
          //           Navigator.of(ctx).pop(true);
          //           showModalBottomSheet(
          //             context: context,
          //             backgroundColor: Colors.transparent,
          //             isScrollControlled: true,
          //             builder: (_) => BlocProvider.value(
          //               value: context.read<PredictionBloc>(),
          //               child: const HotColdBottomSheet(),
          //             ),
          //           );
          //         },
          //         child: const Text(
          //           'Show',
          //           style: TextStyle(
          //             color: AppColors.whiteText,
          //             fontWeight: FontWeight.normal,
          //             fontSize: 12,
          //           ),
          //         ),
          //       ),
          //       TextButton(
          //         onPressed: () => Navigator.of(ctx).pop(true),
          //         child: Text(
          //           'Close',
          //           style: TextStyle(
          //             color: AppColors.whiteText,
          //             fontWeight: FontWeight.normal,
          //             fontSize: 12,
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // );
        } else if (state is PredictionError) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text(
                "Prediction Error",
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 14,
                  color: AppColors.blackText,
                ),
              ),
              content: Text(
                state.message,
                style: const TextStyle(fontSize: 14),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    "Close",
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 14,
                      color: AppColors.blackText,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        if (state is PredictionGenerated) {
          onNumbersSavedSuccessfully();
        }
      },
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.pBlackOpacity,
            centerTitle: true,
            automaticallyImplyLeading: false,
            title: const Text(
              "🎲 LottiIQ",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.whiteText,
                fontSize: 16,
              ),
            ),
            iconTheme: const IconThemeData(color: AppColors.pWhiteOpacity),
            actions: [
              // IconButton(
              //   onPressed: () async {
              //     final accessToken =
              //         await LocalNotificationService.generateFCMAccessToken();
              //     LocalNotificationService.sendNotificationToDeviceToken(
              //       "Testing",
              //       "1,2,3,4,5",
              //       accessToken,
              //       '999',
              //       "1,2,3,4,5",
              //     );
              //   },
              //   icon: Icon(Icons.ballot, color: AppColors.iconWhite),
              // ),
              IconButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (context) => _buildGuideBottomSheet(context),
                  );
                },
                icon: Icon(Icons.info, color: AppColors.iconWhite),
              ),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(right: 5.0),
                child: PopupMenuButton<String>(
                  color: AppColors.pWhiteOpacity,
                  icon: const Icon(Icons.more_vert_outlined),
                  onSelected: (value) async {
                    if (value == 'my_profile') {
                      AdHelper.showInterstitialAd2(
                        onAdDismissed: () {
                          Navigator.pushReplacementNamed(
                            context,
                            '/my_profile',
                          );
                        },
                      );
                    } else if (value == 'messages') {
                      Navigator.pushNamed(context, '/messages');
                    } else if (value == 'feedback') {
                      Navigator.pushNamed(context, '/feedback');
                    } else if (value == 'how_it_works') {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (_) => _buildHowItWorksBottomSheet(context),
                      );
                    } else if (value == 'view_cold_warm') {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (_) => BlocProvider.value(
                          value: context.read<PredictionBloc>(),
                          child: const HotColdBottomSheet(),
                        ),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'messages',
                      child: Row(
                        children: const [
                          Icon(Icons.chat_outlined, color: AppColors.iconGreen),
                          SizedBox(width: 8),
                          Text(
                            'Chat',
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'my_profile',
                      child: Row(
                        children: const [
                          Icon(
                            Icons.person_2_outlined,
                            color: AppColors.iconGreen,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'My Profile',
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'view_cold_warm',
                      child: Row(
                        children: const [
                          Icon(
                            Icons.local_fire_department_outlined,
                            color: AppColors.iconGreen,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'View cold & warm numbers',
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'feedback',
                      child: Row(
                        children: const [
                          Icon(
                            Icons.feedback_outlined,
                            color: AppColors.iconGreen,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Feedback',
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'how_it_works',
                      child: Row(
                        children: const [
                          Icon(
                            Icons.app_registration_outlined,
                            color: AppColors.iconGreen,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'How the app works?',
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelStyle: const TextStyle(
                color: AppColors.whiteText,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              indicatorColor: AppColors.greenText,
              tabs: [
                Tab(
                  icon: Icon(
                    Icons.add_circle_outline,
                    color: AppColors.iconWhite,
                  ),
                  text: 'Pick My Lucky Numbers',
                ),
                Tab(
                  icon: Icon(
                    Icons.online_prediction_outlined,
                    color: AppColors.iconWhite,
                  ),
                  text: 'Winning History',
                ),
              ],
            ),
          ),
          extendBody: true,
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/home.jpeg',
                  fit: BoxFit.fill,
                  alignment: Alignment.topCenter,
                ),
              ),

              // Confetti animation widget positioned at top center
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: const [
                    Colors.green,
                    Colors.blue,
                    Colors.pink,
                    Colors.orange,
                    Colors.purple,
                  ],
                  numberOfParticles: 20,
                  maxBlastForce: 10,
                  minBlastForce: 5,
                  emissionFrequency: 0.05,
                  gravity: .1,
                ),
              ),

              TabBarView(
                controller: _tabController,
                children: const [
                  Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: NumbersGrid(),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: ViewNumbers(),
                  ),
                ],
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: BlocBuilder<AdCubit, List<BannerAd?>>(
              builder: (context, banners) {
                if (banners.isEmpty || banners.any((ad) => ad == null)) {
                  return const SizedBox.shrink();
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      color: Colors.transparent,
                      width: banners[0]!.size.width.toDouble(),
                      height: banners[0]!.size.height.toDouble(),
                      child: AdWidget(ad: banners[0]!),
                    ),
                  ],
                );
              },
            ),
          ),

          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: _showFAB
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FloatingActionButton.extended(
                      heroTag: "random",
                      onPressed: () async {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(10),
                            ),
                          ),
                          builder: (_) {
                            return BlocProvider(
                              create: (_) => RandomPredictionBloc(),
                              child: const RandomPredictBottomSheetContent(),
                            );
                          },
                        );
                      },
                      icon: const Icon(
                        Icons.casino_outlined,
                        color: AppColors.iconWhite,
                      ),
                      label: const Text(
                        "Lucky Dip",
                        style: TextStyle(
                          color: AppColors.whiteText,
                          fontSize: 12,
                        ),
                      ),
                      backgroundColor: AppColors.pGreenOpacity,
                    ),
                    const SizedBox(height: 10),
                    FloatingActionButton.extended(
                      heroTag: "predict",
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(10),
                            ),
                          ),
                          builder: (_) => _buildPredictionBottomSheet(context),
                        );
                      },
                      icon: const Icon(
                        Icons.analytics,
                        color: AppColors.iconWhite,
                      ),
                      label: const Text(
                        "Predict My Win",
                        style: TextStyle(
                          color: AppColors.whiteText,
                          fontSize: 12,
                        ),
                      ),
                      backgroundColor: AppColors.pGreenOpacity,
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}

class NumbersGrid extends StatefulWidget {
  const NumbersGrid({super.key});

  @override
  State<NumbersGrid> createState() => _NumbersGridState();
}

class _NumbersGridState extends State<NumbersGrid>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late AnimationController _controller;
  late List<Animation<Offset>> _animations;
  final int itemCount = 58;
  final List<int> selectedNumbers = [];

  String selectedLottoType = 'Daily Lotto';
  final List<String> options = ['Daily Lotto', 'Lotto', 'JackPot'];

  bool isLoading = false;

  List<int>? lastSavedNumbers;

  late Animation<Offset> _selectedNumbersOffsetAnimation;
  late Animation<double> _selectedNumbersOpacityAnimation;

  late Animation<Offset> _lastSavedOffsetAnimation;
  late Animation<double> _lastSavedOpacityAnimation;

  late Animation<Offset> _addButtonOffsetAnimation;
  late Animation<double> _addButtonOpacityAnimation;

  late ConfettiController _confettiController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _animations = List.generate(itemCount, (index) {
      final start = 0.1 * (index / 10);
      final end = start + 0.4;

      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeIn),
        ),
      );
    });

    _selectedNumbersOffsetAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.7, 0.85, curve: Curves.easeOut),
          ),
        );
    _selectedNumbersOpacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 0.85, curve: Curves.easeIn),
      ),
    );

    _lastSavedOffsetAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.85, 1.0, curve: Curves.easeOut),
          ),
        );
    _lastSavedOpacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.85, 1.0, curve: Curves.easeIn),
      ),
    );

    _addButtonOffsetAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.9, 1.0, curve: Curves.easeOut),
          ),
        );
    _addButtonOpacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.9, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.forward();

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LottoBloc>().add(
        LoadLastSavedNumbersEvent(selectedLottoType),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  int get maxSelection {
    switch (selectedLottoType) {
      case 'Lotto':
        return 6;
      case 'Daily Lotto':
      case 'JackPot':
      default:
        return 5;
    }
  }

  void toggleSelection(int number) async {
    setState(() {
      if (selectedNumbers.contains(number)) {
        selectedNumbers.remove(number);
      } else {
        if (selectedNumbers.length < maxSelection) {
          selectedNumbers.add(number);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('You can only select up to $maxSelection numbers.'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    });
  }

  void onLottoTypeSelected(String label) {
    setState(() {
      selectedLottoType = label;
      selectedNumbers.clear();
      lastSavedNumbers = null;
    });

    context.read<LottoBloc>().add(LoadLastSavedNumbersEvent(label));
  }

  void _playConfetti() {
    _confettiController.play();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final numbers = List.generate(itemCount, (index) => index + 1);
    final scaffoldShow = ScaffoldMessenger.of(context);
    return BlocListener<LottoBloc, LottoState>(
      listener: (context, state) async {
        if (state is LottoSaving) {
          setState(() => isLoading = true);
        } else if (state is LottoSaved) {
          final accessToken =
              await LocalNotificationService.generateFCMAccessToken();

          await LocalNotificationService.sendNotificationToLottiiqTopic(
            "Latest Draw",
            selectedNumbers.join(', '),
            accessToken,
            'lotto',
            selectedNumbers.join(","),
          );

          setState(() {
            isLoading = false;
            selectedNumbers.clear();
          });

          _playConfetti();

          scaffoldShow.showSnackBar(
            const SnackBar(
              content: Text("Your lucky numbers have been locked in! 🔐"),
              behavior: SnackBarBehavior.fixed,
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );

          context.read<LottoBloc>().add(
            LoadLastSavedNumbersEvent(selectedLottoType),
          );
        } else if (state is LastSavedNumbersLoaded) {
          setState(() {
            lastSavedNumbers = state.lastSavedNumbers;
          });
        } else if (state is LottoDuplicateFound) {
          setState(() => isLoading = false);
          showDuplicateBottomSheet(
            context: context,
            selectedLottoType: selectedLottoType,
            selectedNumbers: selectedNumbers,
            confettiController: _confettiController,
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Lotto type toggle buttons with ripple feedback
            Container(
              height: 50,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.pGreyOpacityDarkCard,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: options.map((label) {
                  final isSelected = selectedLottoType == label;
                  return SizedBox(
                    height: 30,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected
                            ? AppColors.pGreenButtonOpacity
                            : Colors.white,
                        elevation: 0,
                        side: BorderSide(
                          color: AppColors.greenText,
                          width: isSelected ? 2 : 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => onLottoTypeSelected(label),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: AppColors.greenText,
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 5),

            // Number Grid with InkWell ripple
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              child: GridView.builder(
                itemCount: numbers.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final number = numbers[index];
                  final isSelected = selectedNumbers.contains(number);
                  return SlideTransition(
                    position: _animations[index],
                    child: InkWell(
                      borderRadius: BorderRadius.circular(40),
                      onTap: () => toggleSelection(number),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppColors.pGreenOpacity
                              : AppColors.pWhiteOpacitySeven,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.pWhiteOpacity
                                : AppColors.pBlackOpacity,
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          '$number',
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? AppColors.whiteText
                                : AppColors.blackText,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Align(
              alignment: Alignment.center,
              child: BlocBuilder<AdCubit, List<BannerAd?>>(
                builder: (context, banners) {
                  if (banners.isEmpty || banners.any((ad) => ad == null)) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        color: Colors.transparent,
                        width: banners[4]!.size.width.toDouble(),
                        height: banners[4]!.size.height.toDouble(),
                        child: AdWidget(ad: banners[4]!),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 5),

            // Selected numbers panel
            SlideTransition(
              position: _selectedNumbersOffsetAnimation,
              child: FadeTransition(
                opacity: _selectedNumbersOpacityAnimation,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pGreyOpacityDarkCard,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(maxSelection, (index) {
                      return Text(
                        index < selectedNumbers.length
                            ? selectedNumbers[index].toString()
                            : "-",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: index < selectedNumbers.length
                              ? AppColors.whiteText
                              : Colors.grey,
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 5),

            // Last saved numbers panel
            if (['Daily Lotto', 'Lotto', 'JackPot'].contains(selectedLottoType))
              SlideTransition(
                position: _lastSavedOffsetAnimation,
                child: FadeTransition(
                  opacity: _lastSavedOpacityAnimation,
                  child: Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.pGreyOpacityDarkCard,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        width: MediaQuery.of(context).size.width,
                        child: lastSavedNumbers?.isEmpty ?? true
                            ? const Text(
                                '- - - - -',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Last winning numbers',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.whiteText,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 4,
                                    children: lastSavedNumbers!
                                        .map(
                                          (num) => Chip(
                                            label: Text(
                                              num.toString(),
                                              style: TextStyle(
                                                color: AppColors.whiteText,
                                                fontSize: 10,
                                              ),
                                            ),
                                            backgroundColor:
                                                AppColors.iconGreen,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                      ),

                      if (lastSavedNumbers != null &&
                          lastSavedNumbers!.isNotEmpty)
                        Positioned(
                          right: 22,
                          top: -2,
                          child: GestureDetector(
                            onTap: () async {
                              final lottoRepo = LottoRepository();
                              final entries = await lottoRepo
                                  .fetchEntriesByType(selectedLottoType);

                              showTotatalNumbers(
                                context: context,
                                totalNumbers: entries.length.toString(),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.whiteText,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.stacked_bar_chart,
                                size: 15,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            // Add Button
            if (['Daily Lotto', 'Lotto', 'JackPot'].contains(selectedLottoType))
              SlideTransition(
                position: _addButtonOffsetAnimation,
                child: FadeTransition(
                  opacity: _addButtonOpacityAnimation,
                  child: Container(
                    height: 100,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pGreyOpacityDarkCard,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    width: MediaQuery.of(context).size.width,
                    child: Center(
                      child: SizedBox(
                        height: 50,
                        width: 180,
                        child: ElevatedButton.icon(
                          icon: isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: AppColors.iconGreen,
                                    strokeWidth: 1,
                                  ),
                                )
                              : Icon(Icons.lock, color: AppColors.iconGreen),
                          onPressed: () async {
                            if (selectedNumbers.length == maxSelection) {
                              context.read<LottoBloc>().add(
                                CheckDuplicateNumbersEvent(
                                  selectedLottoType,
                                  List.from(selectedNumbers),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Please select $maxSelection numbers before locking in.',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          },
                          label: const Text(
                            'Load',
                            style: TextStyle(
                              color: AppColors.greenText,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Confetti widget positioned here so it shows above all
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple,
                ],
                numberOfParticles: 20,
                maxBlastForce: 10,
                minBlastForce: 5,
                emissionFrequency: 0.05,
                gravity: 0.1,
                // adjust size and position as needed
                particleDrag: 0.05,
              ),
            ),
            Container(height: 100, color: Colors.transparent),
          ],
        ),
      ),
    );
  }
}

class ViewNumbers extends StatefulWidget {
  const ViewNumbers({super.key});

  @override
  State<ViewNumbers> createState() => _ViewNumbersState();
}

class _ViewNumbersState extends State<ViewNumbers>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final List<String> options = ['Daily Lotto', 'Lotto', 'JackPot'];
  String selectedLottoType = 'Daily Lotto';

  late AnimationController _controller;
  List<Animation<Offset>> _animations = [];
  late ConfettiController _confettiController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    context.read<LottoBloc>().add(LoadLottoData(selectedLottoType));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await LocalNotificationService.requestNotificationPermissionUnified();
    });
  }

  void _initAnimations(int itemCount) {
    _animations = List.generate(itemCount, (index) {
      final start = 0.1 * (index / itemCount);
      final end = start + 0.3;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeInCirc),
        ),
      );
    });

    _controller.forward(from: 0); // Restart animation on state change
  }

  void onLottoTypeSelected(String type) {
    setState(() => selectedLottoType = type);
    _controller.reset(); // Reset animation when type changes
    context.read<LottoBloc>().add(LoadLottoData(type));
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<LottoBloc, LottoState>(
      builder: (context, state) {
        return SingleChildScrollView(
          child: Column(
            children: [
              // Lotto type selector
              Container(
                height: 50,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pGreyOpacityDarkCard,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: options.map((label) {
                    final isSelected = selectedLottoType == label;
                    return Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        height: 30,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSelected
                                ? AppColors.pGreenButtonOpacity
                                : AppColors.pWhiteOpacity,
                            elevation: 0,
                            side: BorderSide(
                              color: AppColors.greenText,
                              width: isSelected ? 2 : 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => onLottoTypeSelected(label),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: AppColors.greenText,
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 5),
              BlocBuilder<AdCubit, List<BannerAd?>>(
                builder: (context, banners) {
                  if (banners.isEmpty || banners.any((ad) => ad == null)) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        color: Colors.black,
                        width: banners[1]!.size.width.toDouble(),
                        height: banners[1]!.size.height.toDouble(),
                        child: AdWidget(ad: banners[1]!),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 5),

              // Conditional state rendering
              Builder(
                builder: (_) {
                  if (state is LottoLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: CircularProgressIndicator(
                          color: AppColors.iconWhite,
                        ),
                      ),
                    );
                  } else if (state is LottoError) {
                    return Center(
                      child: Text(
                        state.error,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  } else if (state is LottoEmpty) {
                    return const Center(child: Text('No entries found.'));
                  } else if (state is LottoLoaded) {
                    final entries = state.entries;
                    _initAnimations(entries.length);

                    final iconColors = [
                      Colors.red,
                      Colors.green,
                      Colors.blue,
                      Colors.orange,
                      Colors.purple,
                      Colors.teal,
                      Colors.amber,
                    ];

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 150),
                      itemCount: entries.length,
                      itemBuilder: (_, index) {
                        final entry = entries[index];
                        return SlideTransition(
                          position: _animations[index],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                            ),
                            child: Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              color: AppColors.pWhiteOpacity,
                              child: ListTile(
                                leading: Icon(
                                  Icons.numbers,
                                  size: 15,
                                  color: iconColors[index % iconColors.length],
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                  horizontal: 10,
                                ),
                                title: Align(
                                  alignment: Alignment.center,
                                  child: Wrap(
                                    spacing: 4,
                                    children: entry.numbers.map((num) {
                                      return SizedBox(
                                        height: 30,
                                        width: 30,
                                        child: CircleAvatar(
                                          radius: 20,
                                          backgroundColor:
                                              iconColors[index %
                                                  iconColors.length],
                                          child: Text(
                                            num.toString(),
                                            style: const TextStyle(
                                              color: AppColors.whiteText,
                                              fontWeight: FontWeight.normal,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                subtitle: Align(
                                  alignment: Alignment.center,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 5.0),
                                    child: Text(
                                      entry.id,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.normal,
                                        fontSize: 8,
                                      ),
                                    ),
                                  ),
                                ),
                                trailing: PopupMenuButton<String>(
                                  color: AppColors.pWhiteOpacity,
                                  icon: const Icon(Icons.more_vert_outlined),
                                  onSelected: (value) async {
                                    if (value == 'delete') {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: Text(
                                            'Confirm Deletion',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColors.redText,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          content: Text(
                                            'Are you sure you want to delete these numbers?',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: AppColors.blackText,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(false),
                                              child: const Text(
                                                'Cancel',
                                                style: TextStyle(
                                                  color: AppColors.greenText,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(true),
                                              child: Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: AppColors.redText,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        context.read<LottoBloc>().add(
                                          DeleteLottoEntryEvent(
                                            selectedLottoType,
                                            entry.id,
                                          ),
                                        );
                                      }
                                    }

                                    final numberText = entry.numbers.join(', ');

                                    if (value == 'share') {
                                      try {
                                        final box =
                                            context.findRenderObject()
                                                as RenderBox?;
                                        final params = ShareParams(
                                          text:
                                              'My saved lotto numbers for $selectedLottoType: $numberText\n\nShared from LottiIQ',
                                          title: 'LottoIQ Entry',
                                          sharePositionOrigin:
                                              box!.localToGlobal(Offset.zero) &
                                              box.size,
                                        );
                                        final result = await SharePlus.instance
                                            .share(params);
                                        if (result.status ==
                                            ShareResultStatus.success) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Shared successfully!',
                                              ),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Failed to share: $e',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    } else if (value == 'copy') {
                                      await Clipboard.setData(
                                        ClipboardData(text: numberText),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Copied to clipboard'),
                                          backgroundColor:
                                              AppColors.pBlackOpacity,
                                        ),
                                      );
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'copy',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.copy,
                                            color: AppColors.iconGreen,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Copy',
                                            style: TextStyle(
                                              fontWeight: FontWeight.normal,
                                              fontSize: 12,
                                              color: AppColors.blackText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'share',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.share,
                                            color: AppColors.iconGreen,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Share',
                                            style: TextStyle(
                                              fontWeight: FontWeight.normal,
                                              fontSize: 12,
                                              color: AppColors.blackText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete_forever,
                                            color: AppColors.iconRed,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Delete',
                                            style: TextStyle(
                                              fontWeight: FontWeight.normal,
                                              fontSize: 12,
                                              color: AppColors.blackText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),

              Container(height: 100, color: Colors.transparent),
            ],
          ),
        );
      },
    );
  }
}

Widget _buildPredictionBottomSheet(BuildContext context) {
  return _PredictionBottomSheetContent();
}

class _PredictionBottomSheetContent extends StatefulWidget {
  @override
  State<_PredictionBottomSheetContent> createState() =>
      _PredictionBottomSheetContentState();
}

class _PredictionBottomSheetContentState
    extends State<_PredictionBottomSheetContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final ConfettiController _confettiController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  // For lotto type radio button
  final List<String> options = ['Daily Lotto', 'Lotto', 'JackPot'];
  late String selected;

  // For count radio button
  final List<String> countOptions = ['All', '5', '10'];
  late String selectedCount;

  @override
  void initState() {
    super.initState();
    AdHelper.createInterstitialAd();
    AdHelper.createInterstitialAd2();
    selected = options[0];
    selectedCount = countOptions[0];

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(_controller);

    _controller.forward();

    // Initialize confetti controller here
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose(); // Dispose confetti controller here
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> collectionMap = {
      'Daily Lotto': 'dailylotto',
      'Lotto': 'lotto',
      'JackPot': 'jackpot',
    };

    return Stack(
      children: [
        FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return SingleChildScrollView(
                  child: Container(
                    color: AppColors.pBlackOpacity,
                    padding: const EdgeInsets.only(
                      bottom: 20,
                      left: 10,
                      right: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            "View Your Prediction",
                            style: TextStyle(
                              color: AppColors.whiteText,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            "Prediction based on previous winning numbers",
                            style: TextStyle(
                              color: AppColors.whiteText,
                              fontSize: 12,
                            ),
                          ),
                        ),

                        // Lotto type selection
                        Card(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          color: AppColors.pGreyOpacityDarkCard,
                          child: Column(
                            children: options.map((opt) {
                              final isSelected = opt == selected;
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  unselectedWidgetColor:
                                      Colors.white, // Inactive radio color
                                  radioTheme: RadioThemeData(
                                    fillColor:
                                        WidgetStateProperty.resolveWith<Color>((
                                          states,
                                        ) {
                                          if (states.contains(
                                            WidgetState.selected,
                                          )) {
                                            return AppColors
                                                .greenText; // Active color
                                          }
                                          return AppColors
                                              .greyText; // Inactive color
                                        }),
                                  ),
                                ),
                                child: RadioListTile<String>(
                                  activeColor: AppColors
                                      .greenText, // Active color for consistency
                                  title: Text(
                                    opt,
                                    style: const TextStyle(
                                      color: AppColors.whiteText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                  value: opt,
                                  groupValue: selected,
                                  dense: true,
                                  visualDensity: const VisualDensity(
                                    vertical: -4,
                                  ),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setModalState(() {
                                        selected = val;
                                      });
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Count selection
                        Card(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          color: AppColors.pGreyOpacityDarkCard,
                          child: Column(
                            children: countOptions
                                .map(
                                  (opt) => RadioListTile<String>(
                                    activeColor: AppColors.greenText,
                                    title: Text(
                                      opt == "All"
                                          ? "All previous Draws"
                                          : "Last $opt previous Draws",
                                      style: const TextStyle(
                                        color: AppColors.whiteText,
                                        fontSize: 12,
                                      ),
                                    ),
                                    value: opt,
                                    groupValue: selectedCount,
                                    dense:
                                        true, // makes it more compact vertically
                                    visualDensity: VisualDensity(
                                      vertical: -4,
                                    ), // further reduce vertical space
                                    onChanged: (val) {
                                      if (val != null) {
                                        setModalState(() {
                                          selectedCount = val;
                                        });
                                      }
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Prediction Output
                        BlocBuilder<PredictionBloc, PredictionState>(
                          builder: (context, state) {
                            final collection = collectionMap[selected]!;
                            final count = collection == 'lotto' ? 6 : 5;

                            final placeholders = List.generate(
                              count,
                              (index) => Container(
                                width: 40,
                                height: 40,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.pGreenOpacity,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child:
                                    (state is PredictionGenerated &&
                                        index < state.predictedNumbers.length)
                                    ? Text(
                                        "${state.predictedNumbers[index]}",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.whiteText,
                                        ),
                                      )
                                    : const Text(
                                        '-',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: AppColors.whiteText,
                                        ),
                                      ),
                              ),
                            );

                            return Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: placeholders,
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 10),

                        // Predict Button
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.btnGreen,
                              foregroundColor: AppColors.btnWhite,
                            ),
                            onPressed: () async {
                              // Run prediction first
                              final type = collectionMap[selected]!;
                              context.read<PredictionBloc>().add(
                                GeneratePredictionEvent(type, selectedCount),
                              );

                              // Play confetti immediately
                              _confettiController.play();

                              // Future.delayed(Duration(seconds: 2));
                              // // Show ad after prediction is triggered
                              // AdHelper.showInterstitialAd(
                              //   onAdDismissed: () {
                              //     // You can do any additional actions here if needed after ad is closed
                              //   },
                              // );
                            },
                            child: const Text(
                              "Predict",
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.whiteText,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(),

                        // Copy Prediction
                        ListTile(
                          leading: const Icon(
                            Icons.copy,
                            color: AppColors.iconWhite,
                          ),
                          title: const Text(
                            'Copy Prediction',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.whiteText,
                            ),
                          ),
                          onTap: () {
                            final predictionText =
                                context.read<PredictionBloc>().state
                                    is PredictionGenerated
                                ? (context.read<PredictionBloc>().state
                                          as PredictionGenerated)
                                      .predictedNumbers
                                      .join(', ')
                                : '';

                            if (predictionText.isNotEmpty) {
                              Clipboard.setData(
                                ClipboardData(text: predictionText),
                              );
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Prediction copied to clipboard',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.whiteText,
                                    ),
                                  ),
                                  backgroundColor: AppColors.pBlackOpacity,
                                ),
                              );
                            } else {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Select predict first to copy',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.whiteText,
                                    ),
                                  ),
                                  backgroundColor: AppColors.pBlackOpacity,
                                ),
                              );
                            }
                          },
                        ),

                        const Divider(),

                        // Share Prediction
                        ListTile(
                          leading: const Icon(
                            Icons.share,
                            color: AppColors.iconWhite,
                          ),
                          title: const Text(
                            'Share Prediction',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.whiteText,
                            ),
                          ),
                          onTap: () async {
                            final state = context.read<PredictionBloc>().state;
                            final predictionText = state is PredictionGenerated
                                ? state.predictedNumbers.join(', ')
                                : '';

                            if (predictionText.isNotEmpty) {
                              try {
                                final box =
                                    context.findRenderObject() as RenderBox?;
                                final params = ShareParams(
                                  text:
                                      'Here is my prediction for $selected: $predictionText\n\nSent from LottiIQ',
                                  title: 'LottiIQ Prediction',
                                  subject: 'LottiIQ Prediction',
                                  sharePositionOrigin:
                                      box!.localToGlobal(Offset.zero) &
                                      box.size,
                                );

                                final result = await SharePlus.instance.share(
                                  params,
                                );

                                if (result.status ==
                                    ShareResultStatus.success) {
                                  debugPrint('Shared successfully.');
                                } else {
                                  debugPrint('Share dismissed or failed.');
                                }

                                Navigator.pop(context);
                              } catch (e) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Failed to share prediction: $e',
                                      style: const TextStyle(
                                        color: AppColors.whiteText,
                                      ),
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            } else {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Select predict first then share',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.whiteText,
                                    ),
                                  ),
                                  backgroundColor: AppColors.pBlackOpacity,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        // Confetti on top
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          maxBlastForce: 20,
          minBlastForce: 8,
          emissionFrequency: 0.05,
          numberOfParticles: 40,
          gravity: 0.05,
          // adjust size and position as needed
        ),
      ],
    );
  }
}

void showDuplicateBottomSheet({
  required BuildContext context,
  required String selectedLottoType,
  required List<int> selectedNumbers,
  required ConfettiController confettiController, // Pass controller in
}) async {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.pBlackOpacity,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext ctx) {
      return Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning, size: 40, color: Colors.orange),
                const SizedBox(height: 10),
                const Text(
                  'Duplicate numbers found!',
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'This combination already exists. Do you want to force save it anyway?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.btnGreen,
                  ),
                  icon: const Icon(Icons.save, color: AppColors.iconWhite),
                  label: const Text(
                    'Save Duplicate',
                    style: TextStyle(
                      color: AppColors.whiteText,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  onPressed: () async {
                    context.read<LottoBloc>().add(
                      ForceSaveNumbersEvent(selectedLottoType, selectedNumbers),
                    );
                    final accessToken =
                        await LocalNotificationService.generateFCMAccessToken();

                    await LocalNotificationService.sendNotificationToLottiiqTopic(
                      "Latest Draw",
                      selectedNumbers.join(', '),
                      accessToken,
                      'lotto',
                      selectedNumbers.join(','),
                    );

                    // Play confetti before closing
                    confettiController.play();

                    // Wait a little to show confetti animation, then close bottom sheet
                    await Future.delayed(const Duration(seconds: 1));
                    Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.whiteText,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Confetti widget positioned at top center
          ConfettiWidget(
            confettiController: confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            maxBlastForce: 20,
            minBlastForce: 5,
            emissionFrequency: 0.05,
            numberOfParticles: 20,
            gravity: 0.05,
            // adjust size and position as needed
          ),
        ],
      );
    },
  );
}

// totalNumbers
void showTotatalNumbers({
  required BuildContext context,
  required String totalNumbers,
}) async {
  // Play alert sound

  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.pBlackOpacity,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext context) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning, size: 40, color: Colors.orange),
            const SizedBox(height: 10),
            const Text(
              'Total Entry Numbers',
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'These are daily lotto total numbers entered within the app',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.sports_volleyball_rounded,
                  color: AppColors.iconWhite,
                ),
                Text(
                  totalNumbers,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Got it!',
                style: TextStyle(
                  color: AppColors.whiteText,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      );
    },
  );
}

class _DuplicateBottomSheetContent extends StatefulWidget {
  final String selectedLottoType;
  final List<int> selectedNumbers;

  const _DuplicateBottomSheetContent({
    required this.selectedLottoType,
    required this.selectedNumbers,
  });

  @override
  State<_DuplicateBottomSheetContent> createState() =>
      _DuplicateBottomSheetContentState();
}

class _DuplicateBottomSheetContentState
    extends State<_DuplicateBottomSheetContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.pBlackOpacity,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.amber,
                size: 28,
              ),
              const SizedBox(height: 10),
              const Text(
                'Duplicate numbers found!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.whiteText,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'These numbers were already saved. Do you want to save them again anyway?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.whiteText),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey.shade600),
                      ),
                      onPressed: () {
                        Navigator.pop(context); // Close the bottom sheet
                      },
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: AppColors.whiteText),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.iconGreen,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        context.read<LottoBloc>().add(
                          ForceSaveNumbersEvent(
                            widget.selectedLottoType,
                            widget.selectedNumbers,
                          ),
                        );
                      },
                      child: const Text(
                        'Save Duplicate',
                        style: TextStyle(color: AppColors.whiteText),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildGuideBottomSheet(BuildContext context) {
  return StatefulBuilder(
    builder: (context, setModalState) {
      return _GuideBottomSheetContent();
    },
  );
}

class _GuideBottomSheetContent extends StatefulWidget {
  @override
  State<_GuideBottomSheetContent> createState() =>
      _GuideBottomSheetContentState();
}

class _GuideBottomSheetContentState extends State<_GuideBottomSheetContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(_controller);

    // Start animation immediately
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Container(
            color: AppColors.pBlackOpacity,
            padding: const EdgeInsets.only(bottom: 20, left: 10, right: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    "Lotto Number Entry Guide",
                    style: TextStyle(
                      color: AppColors.whiteText,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ✅ Why Use Past Winning Numbers?
                _buildPointSection(
                  icon: Icons.check_circle,
                  title: "Why Use Past Winning Numbers?",
                  points: [
                    "Patterns & Trends: Analyze past draws to spot commonly drawn numbers.",
                    "Higher Relevance: Recent numbers may match current draw cycles.",
                    "Avoid Pure Randomness: Increases your chance of strategic success.",
                  ],
                ),

                const SizedBox(height: 12),

                // 🚫 Avoid This:
                _buildPointSection(
                  icon: Icons.warning,
                  title: "Avoid This:",
                  points: [
                    "Don’t enter random numbers with no basis.",
                    "Avoid repeating the same number multiple times (e.g., 5, 5, 5).",
                    "Don't rely only on 'lucky numbers' unless they've won before.",
                  ],
                ),

                const SizedBox(height: 12),

                // 💡 Tip:
                _buildPointSection(
                  icon: Icons.lightbulb,
                  title: "Tips:",
                  points: [
                    "Focus on the latest 10–20 draws for more relevant numbers.",
                    "Mix older and recent winning numbers for variety.",
                  ],
                ),

                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(
                    Icons.thumb_up,
                    color: AppColors.iconWhite,
                  ),
                  title: const Text(
                    'Got It!',
                    style: TextStyle(fontSize: 12, color: AppColors.whiteText),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// How the app works
Widget _buildHowItWorksBottomSheet(BuildContext context) {
  return StatefulBuilder(
    builder: (context, setModalState) {
      return _HowItWorksBottomSheetContent();
    },
  );
}

class _HowItWorksBottomSheetContent extends StatefulWidget {
  @override
  State<_HowItWorksBottomSheetContent> createState() =>
      _HowItWorksBottomSheetContentState();
}

class _HowItWorksBottomSheetContentState
    extends State<_HowItWorksBottomSheetContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildPointSection({
    required IconData icon,
    required String title,
    required List<String> points,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...points.map(
          (point) => Padding(
            padding: const EdgeInsets.only(left: 26, bottom: 4),
            child: Text(
              "• $point",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Container(
            color: AppColors.pBlackOpacity,
            padding: const EdgeInsets.only(
              bottom: 20,
              left: 12,
              right: 12,
              top: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    "How The App Works",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _buildPointSection(
                  icon: Icons.looks_one,
                  title: "Enter Your Lotto Numbers",
                  points: [
                    "Manually input your chosen lotto numbers easily.",
                    "Save your favorite sets for quick access.",
                    "Use the history feature to track past entries.",
                  ],
                ),

                const SizedBox(height: 12),

                _buildPointSection(
                  icon: Icons.analytics,
                  title: "View Past Winning Numbers & Trends",
                  points: [
                    "Check the latest lotto draw results updated regularly.",
                    "Analyze common winning patterns over time.",
                    "Use historical data to make more informed predictions.",
                  ],
                ),

                const SizedBox(height: 12),

                _buildPointSection(
                  icon: Icons.auto_fix_high,
                  title: "Predict My Win Button",
                  points: [
                    "Located at the bottom right corner.",
                    "Predict the next draw using previous saved winning draws.",
                    "Select the game type: Lotto, Daily Lotto, or Jackpot.",
                    "Choose to predict based on all winning draws or apply filters.",
                  ],
                ),

                const SizedBox(height: 12),

                _buildPointSection(
                  icon: Icons.casino,
                  title: "Lucky Dip Button",
                  points: [
                    "Generates random numbers for you.",
                    "Numbers are guessed and not based on previous winning data.",
                    "A fun way to get quick picks without analysis.",
                  ],
                ),

                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.thumb_up, color: Colors.white70),
                  title: const Text(
                    'Got It!',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// hot and cold numbers

// Map your display names to Firestore collection names
const Map<String, String> collectionMap = {
  'Daily Lotto': 'dailylotto',
  'Lotto': 'lotto',
  'JackPot': 'jackpot',
};

class HotColdBottomSheet extends StatefulWidget {
  const HotColdBottomSheet({super.key});

  @override
  State<HotColdBottomSheet> createState() => _HotColdBottomSheetState();
}

class _HotColdBottomSheetState extends State<HotColdBottomSheet> {
  String selectedLotto = collectionMap.keys.first; // Default selected lotto
  String selectedCountOption = "All"; // Default count option

  Map<String, List<int>> numbers = {"hot": [], "cold": []};
  bool isLoading = false;
  String? errorMessage;

  final List<String> countOptions = ["All", "5", "10"];

  @override
  void initState() {
    super.initState();
    _fetchHotCold();
  }

  void _fetchHotCold() {
    setState(() {
      isLoading = true;
      errorMessage = null;
      numbers = {"hot": [], "cold": []};
    });

    final collectionName = collectionMap[selectedLotto]!;

    context.read<PredictionBloc>().add(
      GenerateHotColdPredictionEvent(
        collectionName: collectionName,
        countOption: selectedCountOption,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PredictionBloc, PredictionState>(
      listener: (context, state) {
        if (state is PredictionLoading) {
          setState(() {
            isLoading = true;
            errorMessage = null;
          });
        } else if (state is PredictionHotColdGenerated) {
          setState(() {
            isLoading = false;
            numbers = state.hotColdNumbers;
            errorMessage = null;
          });
        } else if (state is PredictionError) {
          setState(() {
            isLoading = false;
            errorMessage = state.message;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        color: AppColors.pBlackOpacity,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Text(
                  "Hot and Cold Numbers",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Selected your lotto type",
                style: TextStyle(
                  color: AppColors.whiteText,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),

              // Lotto type radio buttons
              ...collectionMap.keys.map((lottoName) {
                return RadioListTile<String>(
                  title: Text(
                    lottoName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: AppColors.whiteText,
                    ),
                  ),
                  value: lottoName,
                  groupValue: selectedLotto,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      selectedLotto = value;
                    });
                    _fetchHotCold();
                  },
                  activeColor: Colors.greenAccent,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity(vertical: -4),
                );
              }).toList(),

              const SizedBox(height: 10),

              // CountOption radio buttons
              Text(
                "Latest Number of Recent Draws:",
                style: TextStyle(
                  color: AppColors.whiteText,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              ...countOptions.map((option) {
                return RadioListTile<String>(
                  title: Text(
                    option,
                    style: TextStyle(fontSize: 12, color: AppColors.whiteText),
                  ),
                  value: option,
                  groupValue: selectedCountOption,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      selectedCountOption = value;
                    });
                    _fetchHotCold();
                  },
                  activeColor: Colors.greenAccent,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity(vertical: -4),
                );
              }).toList(),

              const SizedBox(height: 16),

              if (isLoading)
                Center(
                  child: CircularProgressIndicator(color: AppColors.iconWhite),
                )
              else if (errorMessage != null)
                Center(
                  child: Text(
                    "Error: $errorMessage",
                    style: TextStyle(color: Colors.redAccent),
                  ),
                )
              else if ((numbers["hot"]?.isEmpty ?? true) &&
                  (numbers["cold"]?.isEmpty ?? true))
                Center(
                  child: Text(
                    "No hot or cold numbers found.",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: AppColors.iconWhite,
                    ),
                  ),
                )
              else ...[
                Text(
                  "🔥 Hot Numbers (Most Played):",
                  style: TextStyle(
                    color: AppColors.iconRed,
                    fontWeight: FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: numbers["hot"]!
                      .map((num) => _numberChip(num, AppColors.iconRed))
                      .toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  "❄️ Cold Numbers (Less Played):",
                  style: TextStyle(
                    color: AppColors.iconBlue,
                    fontWeight: FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: numbers["cold"]!
                      .map((num) => _numberChip(num, AppColors.iconBlue))
                      .toList(),
                ),
              ],

              const SizedBox(height: 20),
              Align(
                alignment: Alignment.bottomLeft,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Got it!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _numberChip(int number, Color color) {
  return SizedBox(
    width: 35,
    height: 35,
    child: Chip(
      label: Center(
        child: Text(
          number.toString(),
          style: const TextStyle(
            color: AppColors.whiteText,
            fontSize: 10,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
      backgroundColor: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
    ),
  );
}

Widget _buildPointSection({
  required IconData icon,
  required String title,
  required List<String> points,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, color: AppColors.whiteText, size: 18),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.whiteText,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      ...points.map(
        (point) => Padding(
          padding: const EdgeInsets.only(left: 24, bottom: 4),
          child: Text(
            "• $point",
            style: const TextStyle(fontSize: 12, color: AppColors.whiteText),
          ),
        ),
      ),
    ],
  );
}

class RandomPredictBottomSheetContent extends StatefulWidget {
  const RandomPredictBottomSheetContent({super.key});

  @override
  State<RandomPredictBottomSheetContent> createState() =>
      _RandomPredictBottomSheetContentState();
}

class _RandomPredictBottomSheetContentState
    extends State<RandomPredictBottomSheetContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  final List<String> options = ['Daily Lotto', 'Lotto', 'JackPot'];
  late String selected;

  @override
  void initState() {
    super.initState();
    selected = options[0];

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> collectionMap = {
      'Daily Lotto': 'dailylotto',
      'Lotto': 'lotto',
      'JackPot': 'jackpot',
    };

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              child: Container(
                color: AppColors.pBlackOpacity,
                padding: const EdgeInsets.only(bottom: 20, left: 10, right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        "Random Prediction",
                        style: TextStyle(
                          color: AppColors.whiteText,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: AppColors.pGreyOpacityDarkCard,
                      child: Column(
                        children: options.map((opt) {
                          final isSelected = opt == selected;
                          return Theme(
                            data: Theme.of(context).copyWith(
                              unselectedWidgetColor:
                                  Colors.white, // Inactive radio color
                              radioTheme: RadioThemeData(
                                fillColor:
                                    WidgetStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      if (states.contains(
                                        WidgetState.selected,
                                      )) {
                                        return AppColors
                                            .greenText; // Active color
                                      }
                                      return AppColors
                                          .greyText; // Inactive color
                                    }),
                              ),
                            ),
                            child: RadioListTile<String>(
                              activeColor: AppColors
                                  .greenText, // Active color for consistency
                              title: Text(
                                opt,
                                style: const TextStyle(
                                  color: AppColors.whiteText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              value: opt,
                              groupValue: selected,
                              dense: true,
                              visualDensity: const VisualDensity(vertical: -4),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() {
                                    selected = val;
                                  });
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Prediction Output
                    BlocBuilder<RandomPredictionBloc, RandomPredictionState>(
                      builder: (context, state) {
                        final collection = collectionMap[selected]!;
                        final count = collection == 'lotto' ? 6 : 5;

                        final placeholders = List.generate(
                          count,
                          (index) => Container(
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.pGreenOpacity,
                              ),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child:
                                (state is RandomPredictionGenerated &&
                                    index < state.predictedNumbers.length)
                                ? Text(
                                    "${state.predictedNumbers[index]}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.normal,
                                      fontSize: 14,
                                      color: AppColors.whiteText,
                                    ),
                                  )
                                : const Text(
                                    '-',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: AppColors.whiteText,
                                    ),
                                  ),
                          ),
                        );

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: placeholders,
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 10),

                    // Predict Button
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.btnGreen,
                          foregroundColor: AppColors.btnWhite,
                        ),
                        onPressed: () {
                          context.read<RandomPredictionBloc>().add(
                            GenerateRandomPrediction(collectionMap[selected]!),
                          );
                        },
                        child: const Text(
                          "Random Prediction",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.whiteText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    const Divider(),

                    // Copy Prediction
                    ListTile(
                      leading: const Icon(
                        Icons.copy,
                        color: AppColors.iconWhite,
                      ),
                      title: const Text(
                        'Copy Prediction',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.whiteText,
                        ),
                      ),
                      onTap: () {
                        final predictionText =
                            context.read<RandomPredictionBloc>().state
                                is RandomPredictionGenerated
                            ? (context.read<RandomPredictionBloc>().state
                                      as RandomPredictionGenerated)
                                  .predictedNumbers
                                  .join(', ')
                            : '';

                        if (predictionText.isNotEmpty) {
                          Clipboard.setData(
                            ClipboardData(text: predictionText),
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Random numbers copied to clipboard',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.whiteText,
                                ),
                              ),
                              backgroundColor: AppColors.pBlackOpacity,
                            ),
                          );
                        } else {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Select & predict first to copy',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.whiteText,
                                ),
                              ),
                              backgroundColor: AppColors.pBlackOpacity,
                            ),
                          );
                        }
                      },
                    ),

                    const Divider(),

                    // Share Prediction
                    ListTile(
                      leading: const Icon(
                        Icons.share,
                        color: AppColors.iconWhite,
                      ),
                      title: const Text(
                        'Share Your Random Prediction',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.whiteText,
                        ),
                      ),
                      onTap: () async {
                        final state = context
                            .read<RandomPredictionBloc>()
                            .state;
                        final predictionText =
                            state is RandomPredictionGenerated
                            ? state.predictedNumbers.join(', ')
                            : '';

                        if (predictionText.isNotEmpty) {
                          try {
                            final box =
                                context.findRenderObject() as RenderBox?;
                            final params = ShareParams(
                              text:
                                  'Here is my prediction for $selected: $predictionText\n\nSent from LottoIQ',
                              title: 'LottoIQ Prediction',
                              subject: 'LottoIQ Prediction',
                              sharePositionOrigin:
                                  box!.localToGlobal(Offset.zero) & box.size,
                            );

                            // Assuming you have SharePlus instance correctly configured
                            final result = await SharePlus.instance.share(
                              params,
                            );

                            if (result.status == ShareResultStatus.success) {
                              debugPrint('Shared successfully.');
                            } else {
                              debugPrint('Share dismissed or failed.');
                            }

                            Navigator.pop(context);
                          } catch (e) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to share prediction: $e',
                                  style: const TextStyle(
                                    color: AppColors.whiteText,
                                  ),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } else {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Select & predict first then share',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.whiteText,
                                ),
                              ),
                              backgroundColor: AppColors.pBlackOpacity,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
