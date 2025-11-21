import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BuyScreen extends StatefulWidget {
  final Function(int) onBought;

  const BuyScreen({Key? key, required this.onBought}) : super(key: key);

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  int coinsToBuy = 100;
  bool isConnected = true;
  bool watchingAds = false;
  int adsWatched = 0;
  int adsToWatch = 0;
  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoaded = false;
  StreamSubscription? connectivitySub;

  final int coinsPerAd = 50;
  final String rewardedAdUnitId = 'ca-app-pub-2933597912236858/1563645179';

  int userCoins = 0;

  @override
  void initState() {
    super.initState();
    _loadCoins();
    _checkConnection();
    _initAds();
    connectivitySub = Connectivity().onConnectivityChanged.listen((result) {
      setState(() {
        isConnected = result != ConnectivityResult.none;
      });
    });
  }

  Future<void> _loadCoins() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userCoins = prefs.getInt('coins') ?? 0;
    });
  }

  Future<void> _checkConnection() async {
    final result = await Connectivity().checkConnectivity();
    setState(() {
      isConnected = result != ConnectivityResult.none;
    });
  }

  Future<void> _initAds() async {
    await MobileAds.instance.initialize();
    _loadRewardedAd();
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          setState(() {
            _rewardedAd = ad;
            _isRewardedAdLoaded = true;
          });
        },
        onAdFailedToLoad: (error) {
          setState(() {
            _rewardedAd = null;
            _isRewardedAdLoaded = false;
          });
          _showSnackBar('Ad failed to load. Please try again.');
        },
      ),
    );
  }

  Future<void> _shopCoins() async {
    if (!isConnected) {
      _showSnackBar('Connect to the internet to get coins by watching ads!');
      return;
    }
    setState(() {
      watchingAds = true;
      adsWatched = 0;
      adsToWatch = (coinsToBuy / coinsPerAd).ceil();
    });
    _showRewardedAds();
  }

  void _showRewardedAds() async {
    if (!_isRewardedAdLoaded) {
      _showSnackBar('Loading ad, please wait...');
      _loadRewardedAd();
      return;
    }
    int remaining = adsToWatch - adsWatched;
    if (remaining <= 0) {
      setState(() {
        watchingAds = false;
      });
      // Don't credit again, already credited after each ad completed
      _showSnackBar('All ads watched! Coins credited.');
      return;
    }
    _rewardedAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        setState(() {
          _isRewardedAdLoaded = false;
        });
        _loadRewardedAd();
        // Show next ad if needed
        if (adsWatched < adsToWatch) {
          _showRewardedAds();
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        setState(() {
          _isRewardedAdLoaded = false;
        });
        _showSnackBar('Ad failed. Please try again.');
        _loadRewardedAd();
      },
    );
    _rewardedAd?.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) async {
        setState(() {
          adsWatched += 1;
        });
        await _creditCoins(coinsPerAd);
        _showSnackBar('You received $coinsPerAd coins!');
      },
    );
  }

  Future<void> _creditCoins(int coins) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int prevCoins = prefs.getInt('coins') ?? 0;
    int newCoins = prevCoins + coins;
    await prefs.setInt('coins', newCoins);
    setState(() {
      userCoins = newCoins;
    });
    widget.onBought(coins);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.amber[200],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _refreshAds() async {
    setState(() {
      _isRewardedAdLoaded = false;
      _rewardedAd?.dispose();
      _rewardedAd = null;
    });
    await Future.delayed(Duration(milliseconds: 350));
    _loadRewardedAd();
  }

  @override
  void dispose() {
    connectivitySub?.cancel();
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text('Buy Coins', style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.indigo),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.indigo),
            tooltip: "Refresh Ad",
            onPressed: _refreshAds,
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildConnectionCard(),
              const SizedBox(height: 20),
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                color: Colors.indigo,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.monetization_on, color: Colors.amber, size: 32),
                          const SizedBox(width: 10),
                          Text('Earn Coins (Watch Ads)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text('Coins:', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 12),
                          DropdownButton<int>(
                            value: coinsToBuy,
                            dropdownColor: Colors.indigo,
                            items: [100, 500, 1000, 5000, 10000]
                                .map((v) => DropdownMenuItem(value: v, child: Text('$v', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => coinsToBuy = val);
                            },
                          ),
                          const SizedBox(width: 20),
                          Text('Ads: ${(coinsToBuy / coinsPerAd).ceil()}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: !watchingAds && isConnected && _isRewardedAdLoaded
                              ? _shopCoins
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            minimumSize: const Size(120, 46),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: _isRewardedAdLoaded
                              ? const Text('Watch Ads & Get Coins', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo))
                              : const Text('Loading Ads...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      watchingAds
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Watching Ads...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                LinearProgressIndicator(
                                  value: adsWatched / (adsToWatch > 0 ? adsToWatch : 1),
                                  minHeight: 8,
                                  backgroundColor: Colors.white24,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
                                ),
                                Text('Watched: $adsWatched / $adsToWatch',
                                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                              ],
                            )
                          : const SizedBox(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Text('Your Coins', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo, fontSize: 18)),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.monetization_on, color: Colors.amber),
                          Text(' $userCoins', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionCard() {
    return Card(
      color: isConnected ? Colors.green.shade100 : Colors.red.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              isConnected ? Icons.wifi : Icons.wifi_off,
              color: isConnected ? Colors.green : Colors.red,
              size: 28,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isConnected
                    ? 'Connected to Internet'
                    : 'No Internet Connection. Please connect to shop coins!',
                style: TextStyle(
                  color: isConnected ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}