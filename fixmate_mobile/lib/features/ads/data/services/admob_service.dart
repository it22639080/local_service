import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobService {
  AdMobService._();

  static const androidBannerTestId = 'ca-app-pub-3940256099942544/6300978111';
  static const androidRewardedTestId = 'ca-app-pub-3940256099942544/5224354917';

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  static BannerAd loadBannerAd({
    required void Function() onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: androidBannerTestId,
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed(error);
        },
      ),
      request: const AdRequest(),
    );
    ad.load();
    return ad;
  }

  static void loadRewardedAd({
    required void Function(RewardedAd ad) onLoaded,
    required void Function(LoadAdError error) onFailed,
  }) {
    RewardedAd.load(
      adUnitId: androidRewardedTestId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: onLoaded,
        onAdFailedToLoad: onFailed,
      ),
    );
  }
}
