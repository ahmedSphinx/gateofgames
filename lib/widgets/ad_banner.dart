import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../global/constarcts.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});
  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && !kDebugMode) {
      _loadBannerAd();
    }
  }

  void _loadBannerAd() {
    setState(() {
      _isLoading = true;
      _isAdLoaded = false;
      _errorMsg = null;
    });
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-9581240783433571/5775329951', // test ad ID
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
            _isLoading = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          setState(() {
            _isAdLoaded = false;
            _isLoading = false;
            Constarcts.myLoggingF(error.message);
            _errorMsg = 'فشل تحميل الإعلان';
          });
        },
      ),
    );
    if (!kIsWeb && !kDebugMode) {
      _bannerAd!.load();
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Builder(
        builder: (context) {
          if (_isLoading) {
            return SizedBox(
              height: AdSize.banner.height.toDouble(),
              //  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          } else if (_errorMsg != null) {
            return SizedBox(
              height: AdSize.banner.height.toDouble(),
              child: Center(
                child: Text(
                  _errorMsg!,
                  style: const TextStyle(fontFamily: 'JannaR', color: Colors.white),
                ),
              ),
            );
          } else if (!_isAdLoaded || _bannerAd == null) {
            return const SizedBox.shrink();
          } else {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            );
          }
        },
      ),
    );
  }
}
