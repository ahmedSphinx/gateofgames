import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

import '../global/constants.dart';

class InterstitialAdWidget {
  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;
  static InterstitialAdWidget interstitialAd = InterstitialAdWidget();

  Future<bool> loadAd({required VoidCallback? onAdClosed, VoidCallback? onAdFailed}) async {
    if (!kIsWeb && !kDebugMode) {
      await InterstitialAd.load(
        adUnitId: 'ca-app-pub-9581240783433571/7099804319',
        request: const AdRequest(),

        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _isAdLoaded = true;
            _interstitialAd!.setImmersiveMode(true);
            _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            

              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _isAdLoaded = false;
                if (onAdClosed != null) onAdClosed();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                _isAdLoaded = false;
                Constarcts.myLoggingINS(error);
                Constarcts.myLoggingF('Ad failed to show: $error');
                _interstitialAd = null;
                _isAdLoaded = false;
                if (onAdFailed != null) {
                  Constarcts.myLoggingF('Ad failed to load');
                }

                if (onAdFailed != null) onAdFailed();
              },
            );
          },
          onAdFailedToLoad: (error) {
            _isAdLoaded = false;
            if (onAdFailed != null) onAdFailed();
          },
        ),
      );
      return _isAdLoaded;
    } else {
      Constarcts.myLoggingF('Interstitial ad not loaded on web or debug mode');
      return false; // لا يتم تحميل الإعلان في وضع الويب أو وضع التصحيح
    }
  }

  void showAd() {
    if (_isAdLoaded && _interstitialAd != null) {
      Constarcts.myLoggingF('Showing interstitial ad now ready: $_isAdLoaded');
      if (!kIsWeb && !kDebugMode) {
        _interstitialAd!.show();
      } else {
        Constarcts.myLoggingF('Interstitial ad not shown on web or debug mode');
      }
    }
  }
}

/// طريقة الاستخدام في MainScreen:
///
/// final interstitialAd = InterstitialAdWidget();
/// interstitialAd.loadAd(onAdClosed: () {
///   // ما تريده بعد إغلاق الإعلان
/// });
///
/// // لعرض الإعلان:
/// interstitialAd.showAd();
