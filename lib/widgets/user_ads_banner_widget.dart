import 'dart:async'; // تم إضافة هذه المكتبة
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gateofgames/global/constarcts.dart';
import 'package:gateofgames/global/user_data.dart';
import 'package:gateofgames/screens/user_screens/my_ads/ads_packages_perview_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class UnifiedAdsBannerWidget extends StatefulWidget {
  final double? height;
  final double? width;
  final String? styleName;

  const UnifiedAdsBannerWidget({super.key, required this.height, required this.width, required this.styleName});

  @override
  State<UnifiedAdsBannerWidget> createState() => _UnifiedAdsBannerWidgetState();
}

Map<String, int> _localViewCounts = {}; // عداد محلي لمرات المشاهدة

class _UnifiedAdsBannerWidgetState extends State<UnifiedAdsBannerWidget> {
  Timer? _adViewUpdateTimer; // مؤقت لتحديث عدد المشاهدات
  Timer? _adAutoSwitchTimer; // مؤقت لتغيير الإعلان تلقائيًا
  int currentAdIndex = 0;
  int lastAdIndex = -1; // Track last shown ad for accurate view counting
  List ads = [];
  List activeAds = [];
  bool isLoading = true;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    fetchAds();
    _adViewUpdateTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _updateAdViewsInFirebase();
    });
    // Constarcts.myLoggingF('_adViewUpdateTimertimer ${_adViewUpdateTimer!.tick}');
    _adAutoSwitchTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (ads.isNotEmpty) {
        AdsData.getNextAd();
      }
    });
    // Constarcts.myLoggingF('_adAutoSwitchTimertimer ${_adAutoSwitchTimer!.tick}');
  }

  @override
  void dispose() {
    _adViewUpdateTimer?.cancel();
    _adAutoSwitchTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchAds() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });
    try {
      ads = AdsData.data as List;
      if (ads.isEmpty) {
        errorMsg = 'لا توجد إعلانات متاحة حالياً';
        isLoading = false;
        setState(() {});
        return;
      }
      // تصفية الإعلانات غير المنتهية فقط
      activeAds = ads.where((ad) {
        DateTime? expireDate;
        final expireRaw = ad['expire_date'];
        if (expireRaw != null) {
          if (expireRaw is Timestamp) {
            expireDate = expireRaw.toDate();
          } else if (expireRaw is String) {
            expireDate = DateTime.tryParse(expireRaw);
          }
        }
        return ad['status'] == 'active' && (expireDate == null || expireDate.isAfter(DateTime.now()));
      }).toList();
      currentAdIndex = 0;
      // تسجيل أول مشاهدة بعد التحميل
      if (activeAds.isNotEmpty && activeAds[0]['id'] != null) {
        _incrementAdViewCount(activeAds[0]['id'].toString());
      }
    } catch (e) {
      errorMsg = e.toString();
    }
    setState(() {
      isLoading = false;
    });
  }

  void _incrementAdViewCount(String adId) {
    // Constarcts.myLoggingF('Incrementing view count for ad: $adId');
    _localViewCounts.update(adId, (value) {
      //  Constarcts.myLoggingF('Incrementing view count for ad: $adId, current count: $value');
      return value + 1;
    }, ifAbsent: () => 1);
    //setState(() {});
  }

  Future<void> _updateAdViewsInFirebase() async {
    if (_localViewCounts.isEmpty) return;

    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    _localViewCounts.forEach((adId, countxt) {
      final adRef = firestore.collection('ads').doc(adId);
      batch.update(adRef, {'views': FieldValue.increment(countxt)});
      AdsData.syncImpressions();
    });

    try {
      await batch.commit();
      // إعادة تعيين العدادات المحلية بعد التحديث الناجح
      _localViewCounts.clear();
      //setState(() {
      //});
    } catch (e) {
      // التعامل مع الأخطاء
      Constarcts.myLoggingF('Error updating ad views: $e');
    }
  }

  void showNextAd() {
    if (activeAds.isEmpty) return;
    currentAdIndex = (currentAdIndex + 1) % activeAds.length;
    setState(() {
      Constarcts.myLoggingF('showNextAd: $currentAdIndex');
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        if (currentAdIndex >= activeAds.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                currentAdIndex = 0;
              });
            }
          });
          return SizedBox.shrink();
        }
        final ad = activeAds[currentAdIndex];
        DateTime? expireDate;
        final expireRaw = ad['expire_date'];
        if (expireRaw != null) {
          if (expireRaw is Timestamp) {
            expireDate = expireRaw.toDate();
          } else if (expireRaw is String) {
            expireDate = DateTime.tryParse(expireRaw);
          }
        }
        var isExpired = (expireDate != null && expireDate.isBefore(DateTime.now()));
        if (isExpired) {
          // تخطي الإعلان المنتهي تلقائيًا
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showNextAd();
          });
          return SizedBox.shrink();
        }
        // Only increment view count when ad index changes
        if (lastAdIndex != currentAdIndex && ad['id'] != null) {
          _incrementAdViewCount(ad['id'].toString());
          lastAdIndex = currentAdIndex;
        }
        if (widget.styleName == 'services') {
          final double maxW = widget.width ?? constraints.maxWidth;
          final double maxH = widget.height ?? constraints.maxHeight;
          final double imageHeight = (maxH > 0 ? maxH : 120) * 0.7;
          if (isLoading) {
            return Container(
              margin: EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.08), spreadRadius: 1, blurRadius: 16, offset: Offset(0, 6))],
                border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
              ),
              width: maxW,
              constraints: BoxConstraints(minHeight: 22 * (maxH / 22)),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (errorMsg != null) {
            return Container(
              margin: EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
              ),
              width: maxW,
              constraints: BoxConstraints(minHeight: 22 * (maxH / 22)),
              child: Center(
                child: Text('خطأ في تحميل الإعلانات: $errorMsg', style: TextStyle(color: Colors.red)),
              ),
            );
          }

          return Card(
            elevation: 8,
            margin: EdgeInsets.only(bottom: 2.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.amberAccent, width: 3.2),
                borderRadius: BorderRadius.circular(2.h),
              ),
              child: Padding(
                padding: EdgeInsets.all(2.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 18.w,
                      height: 18.w,
                      margin: EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(16)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: ad['image_url'] ?? '',
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 40, color: colorScheme.primary),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            ad['title'] ?? '',
                            style: TextStyle(fontSize: 18 * (maxW / 400), fontFamily: 'JannaR', color: colorScheme.primary, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          //  SizedBox(height: 10),
                          Text(
                            ad['description'] ?? '',
                            style: TextStyle(fontSize: 14 * (maxW / 400), fontFamily: 'JannaR', color: colorScheme.onSurface.withOpacity(0.8)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          // SizedBox(height: 10),
                          SizedBox(
                            width: maxW,
                            child: Tooltip(
                              message: 'عرض تفاصيل الإعلان',
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.amber,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  elevation: 2,
                                ),
                                onPressed: () {
                                  showDetails(context, ad, maxW, maxH, colorScheme);
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.info_outline, size: 18),
                                    SizedBox(width: 6),
                                    Text(
                                      'عرض المزيد',
                                      style: TextStyle(color: Colors.white, fontFamily: 'JannaR', fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 14 * (maxW / 400)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (false)
                            if (ad['link'] != null && ad['link'].toString().isNotEmpty)
                              SizedBox(
                                width: maxW,
                                child: Tooltip(
                                  message: 'زيارة رابط الإعلان',
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      elevation: 2,
                                    ),
                                    onPressed: () async {
                                      final url = ad['link'];
                                      if (url != null && url.isNotEmpty) {
                                        final uri = Uri.parse(url);
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                                        }
                                      }
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.open_in_new, size: 18),
                                        SizedBox(width: 6),
                                        Text('زيارة الرابط', style: TextStyle(fontSize: 14 * (maxW / 400))),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        } else if (widget.styleName == 'products') {
          final double maxW = widget.width ?? constraints.maxWidth;
          final double maxH = widget.height ?? constraints.maxHeight;
          final double imageHeight = (maxH > 0 ? maxH : 150) * .7;
          if (isLoading) {
            return Container(
              margin: EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.08), spreadRadius: 1, blurRadius: 16, offset: Offset(0, 6))],
                border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
              ),
              width: double.infinity,
              constraints: BoxConstraints(minHeight: 22 * (maxH / 22)),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (errorMsg != null) {
            return Container(
              margin: EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
              ),
              width: double.infinity,
              constraints: BoxConstraints(minHeight: 22 * (maxH / 22)),
              child: Center(
                child: Text('خطأ في تحميل الإعلانات: $errorMsg', style: TextStyle(color: Colors.red)),
              ),
            );
          }
          if (activeAds.isEmpty) {
            return Container(
              margin: EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.08), spreadRadius: 1, blurRadius: 16, offset: Offset(0, 6))],
                border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
              ),
              width: double.infinity,
              constraints: BoxConstraints(minHeight: 22 * (maxH / 22)),
              child: Center(
                child: Text(
                  'لا توجد إعلانات متاحة حالياً',
                  style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            );
          }

          return GestureDetector(
            onTap: () async {
              showDetails(context, ad, maxW, maxH, colorScheme);
            },
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 0.5 * (maxH / 22)),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.08), spreadRadius: 1, blurRadius: 16, offset: Offset(0, 6))],
                border: Border.all(color: Colors.amber, width: 3.2),
              ),
              width: double.infinity,
              constraints: BoxConstraints(minHeight: 22 * (maxH / 22)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ad['image_url'] != null && ad['image_url'].toString().isNotEmpty)
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                        color: colorScheme.surfaceVariant,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                        child: CachedNetworkImage(
                          imageUrl: ad['image_url'],
                          width: double.infinity,
                          height: imageHeight,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(height: imageHeight, alignment: Alignment.center, child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => Container(
                            height: imageHeight,
                            color: colorScheme.surfaceVariant,
                            child: Icon(Icons.broken_image, size: imageHeight * 0.4, color: colorScheme.onSurface.withOpacity(0.5)),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.all(maxW * 0.03),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ad['title'],
                          style: TextStyle(fontSize: 25 * (maxW / 400), fontFamily: 'JannaR', color: colorScheme.primary, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        SizedBox(height: 4),
                        Text(
                          ad['description'],
                          style: TextStyle(fontSize: 15 * (maxW / 400), fontFamily: 'JannaR', color: colorScheme.onSurface.withOpacity(0.8)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        SizedBox(
                          width: maxW,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              elevation: 2,
                            ),
                            icon: Icon(Icons.info_outline, size: 18),
                            label: Text(
                              'عرض المزيد',
                              style: TextStyle(fontSize: 14 * (maxW / 400), fontFamily: 'JannaR', fontWeight: FontWeight.bold, letterSpacing: 1.2),
                            ),
                            onPressed: () {
                              showDetails(context, ad, maxW, maxH, colorScheme);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Container(
          margin: EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: colorScheme.error,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.08), spreadRadius: 1, blurRadius: 16, offset: Offset(0, 6))],
            border: Border.all(color: colorScheme.primary.withOpacity(0.10), width: 1.2),
          ),
          width: double.infinity,
          //constraints: BoxConstraints(minHeight: 22 * (maxH / 22)),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  void showDetails(BuildContext context, ad, double maxW, double maxH, ColorScheme colorScheme) {
    showDialog(
      context: context,
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ad['id'] != null) {
            _incrementAdViewCount(ad['id'].toString());
            FirebaseFirestore.instance.collection('ads').doc(ad['id'].toString()).update({'clicks': FieldValue.increment(1)});
          }
        });

        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: .9),
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CachedNetworkImage(
                        imageUrl: ad['image_url'],
                        fit: BoxFit.contain,
                        width: maxW,
                        height: maxH * (2 / 3),
                        errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 40, color: colorScheme.primary),
                        placeholder: (context, url) => Center(child: CircularProgressIndicator(color: colorScheme.primary)),
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      ad['title'],
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19, color: colorScheme.primary, fontFamily: 'JannaR'),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    if (ad['description'] != null && ad['description'].toString().isNotEmpty)
                      Text(
                        ad['description'],
                        style: TextStyle(fontSize: 15, color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                    SizedBox(height: 10),
                    if (ad['link'] != null && ad['link'].toString().isNotEmpty)
                      SizedBox(
                        width: maxW, // Adjust width as needed
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          icon: Icon(Icons.open_in_new, size: 18),
                          label: Text('زيارة الرابط', style: TextStyle(fontSize: 14 * (maxW / 400))),
                          onPressed: () async {
                            final url = ad['link'];
                            if (url != null && url.isNotEmpty) {
                              final uri = Uri.parse(url);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              }
                            }
                          },
                        ),
                      ),

                    if ((ad['title'] != null && ad['title'].toString().isNotEmpty && ad['title'] == "ضع إعلانك هنا !") || ad['owner'] == '+201234567891')
                      SizedBox(
                        width: maxW, // Adjust width as needed
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          icon: Icon(Icons.open_in_new, size: 18),
                          label: Text(
                            'ابداء الان !',
                            style: TextStyle(fontSize: 14 * (maxW / 400), fontFamily: 'JannaR', fontWeight: FontWeight.bold, letterSpacing: 1.2),
                          ),
                          onPressed: () async {
                            Navigator.of(context).push(MaterialPageRoute(builder: (context) => AdPackagesPage()));
                          },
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
  }
}
